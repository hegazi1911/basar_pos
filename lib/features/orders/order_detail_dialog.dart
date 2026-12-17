import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/app_scope.dart';
import '../../app/exports.dart';
import '../../app/format.dart';
import '../../app/theme.dart';
import '../../app/widgets.dart';
import '../../data/models/models.dart';
import 'receipt_preview_dialog.dart';

/// لون وأيقونة كل حالة، مستخدمين في القايمة والتفاصيل.
Color statusColor(OrderStatus status) {
  switch (status) {
    case OrderStatus.pending:
      return AppColors.textMuted;
    case OrderStatus.inProgress:
      return AppColors.accent;
    case OrderStatus.labOrdered:
      return AppColors.primary;
    case OrderStatus.labReceived:
      return AppColors.primary;
    case OrderStatus.ready:
      return AppColors.success;
    case OrderStatus.delivered:
      return AppColors.success;
    case OrderStatus.cancelled:
      return AppColors.danger;
  }
}

IconData statusIcon(OrderStatus status) {
  switch (status) {
    case OrderStatus.pending:
      return Icons.schedule;
    case OrderStatus.inProgress:
      return Icons.build_outlined;
    case OrderStatus.labOrdered:
      return Icons.local_shipping_outlined;
    case OrderStatus.labReceived:
      return Icons.inventory_outlined;
    case OrderStatus.ready:
      return Icons.check_circle_outline;
    case OrderStatus.delivered:
      return Icons.done_all;
    case OrderStatus.cancelled:
      return Icons.cancel_outlined;
  }
}

/// التفاصيل: الأوردر زي ما المحل بيقراه، ومعاه أزرار الحالة.
class OrderDetailDialog extends StatefulWidget {
  const OrderDetailDialog({super.key, required this.order, this.readOnly = false});

  final Order order;

  /// The employee sees the same order, without the buttons that change it.
  final bool readOnly;

  @override
  State<OrderDetailDialog> createState() => _OrderDetailDialogState();
}

class _OrderDetailDialogState extends State<OrderDetailDialog> {
  late Order _order = widget.order;
  bool _busy = false;

  Future<void> _setStatus(OrderStatus status) async {
    if (_busy || status == _order.status) {
      return;
    }
    setState(() => _busy = true);
    try {
      final Order updated =
          await AppScope.of(context).orders.updateStatus(_order.id, status);
      if (mounted) {
        setState(() {
          _order = updated;
          _busy = false;
        });
      }
    } catch (error) {
      if (mounted) {
        setState(() => _busy = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('مش قادر أغير الحالة: $error')),
        );
      }
    }
  }

  Future<void> _copyReceipt() async {
    await Clipboard.setData(ClipboardData(text: Exports.orderReceipt(_order)));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('اتنسخ إيصال أوردر #${_order.orderNo}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760, maxHeight: 720),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'أوردر #${_order.orderNo}',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${Fmt.dateTime(_order.createdAt)} · '
                            '${Fmt.orderType(_order.type)}',
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    StatusPill(
                      label: Fmt.orderStatus(_order.status),
                      color: statusColor(_order.status),
                      icon: statusIcon(_order.status),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(_order),
                      icon: const Icon(Icons.close, size: 20),
                    ),
                  ],
                ),
                const Divider(height: 26, color: AppColors.border),
                _row('العميل', _order.customerName),
                _row(
                  'الموبايل',
                  _order.customerPhone.isEmpty ? '—' : _order.customerPhone,
                ),
                _row(
                  'التسليم',
                  _order.promisedAt == null
                      ? '—'
                      : Fmt.date(_order.promisedAt!),
                ),
                const SizedBox(height: 16),
                const Text(
                  'الأصناف',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                AppTable(
                  headers: const <String>[
                    'الصنف',
                    'المواصفات',
                    'الكمية',
                    'السعر',
                    'الإجمالي',
                  ],
                  flexes: const <int>[4, 5, 2, 2, 2],
                  alignments: const <TextAlign>[
                    TextAlign.start,
                    TextAlign.start,
                    TextAlign.center,
                    TextAlign.end,
                    TextAlign.end,
                  ],
                  rows: <List<Widget>>[
                    for (final OrderLine line in _order.lines)
                      <Widget>[
                        Text(line.description),
                        Text(
                          line.lensSpecSummary.isEmpty
                              ? '—'
                              : line.lensSpecSummary,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textMuted,
                          ),
                        ),
                        Text('${line.quantity}'),
                        Text(Fmt.money(line.unitPrice)),
                        Text(Fmt.money(line.total)),
                      ],
                  ],
                ),
                if (_order.prescription != null &&
                    !_order.prescription!.isEmpty) ...<Widget>[
                  const SizedBox(height: 16),
                  const Text(
                    'الروشتة',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 8),
                  _prescription(_order.prescription!),
                ],
                if (_order.repair != null) ...<Widget>[
                  const SizedBox(height: 16),
                  const Text(
                    'تفاصيل الإصلاح',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 6),
                  _row('نوع النظارة', _order.repair!.glassesType),
                  _row(
                    'العيب',
                    _order.repair!.fault.isEmpty ? '—' : _order.repair!.fault,
                  ),
                ],
                const Divider(height: 26, color: AppColors.border),
                _row('الإجمالي', Fmt.money(_order.total), bold: true),
                _row('المدفوع', Fmt.money(_order.amountPaid)),
                _row(
                  'الباقي',
                  Fmt.money(_order.remaining),
                  bold: true,
                  color: _order.remaining == 0
                      ? AppColors.success
                      : AppColors.danger,
                ),
                const SizedBox(height: 14),
                Row(
                  children: <Widget>[
                    FilledButton.icon(
                      onPressed: () => showReceiptPreview(context, _order),
                      icon: const Icon(Icons.print_outlined, size: 18),
                      label: const Text('طباعة الإيصال'),
                    ),
                    const SizedBox(width: 10),
                    OutlinedButton.icon(
                      onPressed: _copyReceipt,
                      style: OutlinedButton.styleFrom(
                        backgroundColor: Colors.white,
                        side: const BorderSide(color: AppColors.border),
                      ),
                      icon: const Icon(Icons.receipt_long_outlined, size: 18),
                      label: const Text('نسخ الإيصال'),
                    ),
                  ],
                ),
                if (widget.readOnly) ...<Widget>[
                  const SizedBox(height: 10),
                  const Text(
                    'تغيير الحالة من صلاحية المشرف',
                    style: TextStyle(fontSize: 11, color: AppColors.textMuted),
                  ),
                ] else ...<Widget>[
                const SizedBox(height: 18),
                const Text(
                  'حالة الأوردر',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    for (final OrderStatus status in OrderStatus.values)
                      _StatusButton(
                        label: Fmt.orderStatus(status),
                        selected: _order.status == status,
                        color: statusColor(status),
                        onTap: _busy ? null : () => _setStatus(status),
                      ),
                  ],
                ),
                ],
                if (_busy)
                  const Padding(
                    padding: EdgeInsets.only(top: 12),
                    child: LinearProgressIndicator(minHeight: 2),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _prescription(Prescription prescription) {
    String cell(EyePrescription eye, String column) {
      switch (column) {
        case 'SPH':
          return eye.sph == null ? '—' : '${eye.sph}';
        case 'CYL':
          return eye.cyl == null ? '—' : '${eye.cyl}';
        case 'AXIS':
          return eye.axis == null ? '—' : '${eye.axis}';
        case 'ADD':
          return eye.add == null ? '—' : '${eye.add}';
        case 'PD':
          return eye.pd == null ? '—' : '${eye.pd}';
      }
      return '—';
    }

    const List<String> columns = <String>['SPH', 'CYL', 'AXIS', 'ADD', 'PD'];
    return AppTable(
      headers: <String>['العين', ...columns],
      flexes: const <int>[3, 2, 2, 2, 2, 2],
      rows: <List<Widget>>[
        <Widget>[
          const Text('يمين'),
          for (final String column in columns)
            Text(cell(prescription.right, column)),
        ],
        <Widget>[
          const Text('شمال'),
          for (final String column in columns)
            Text(cell(prescription.left, column)),
        ],
      ],
    );
  }

  Widget _row(String label, String value, {bool bold = false, Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
              color: color ?? AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusButton extends StatelessWidget {
  const _StatusButton({
    required this.label,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? color.withOpacity(0.12) : Colors.white,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: selected ? color : AppColors.border,
              width: selected ? 1.6 : 1,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: selected ? color : AppColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}
