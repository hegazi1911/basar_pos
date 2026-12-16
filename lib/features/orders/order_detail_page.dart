import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../app/format.dart';
import '../../app/widgets.dart';
import '../../data/models/models.dart';
import '../../data/repositories/repositories.dart';
import '../pos/payment_sheet.dart';

class OrderDetailPage extends StatefulWidget {
  const OrderDetailPage({super.key, required this.orderId});

  final String orderId;

  @override
  State<OrderDetailPage> createState() => _OrderDetailPageState();
}

class _OrderDetailPageState extends State<OrderDetailPage> {
  Order? _order;
  String? _error;
  bool _loading = true;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started) {
      _started = true;
      _load();
    }
  }

  Future<void> _load() async {
    final AppServices services = AppScope.of(context);
    try {
      final Order order = await services.orders.getOrder(widget.orderId);
      if (mounted) {
        setState(() {
          _order = order;
          _loading = false;
        });
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _error = '$error';
          _loading = false;
        });
      }
    }
  }

  Future<void> _changeStatus() async {
    final Order? order = _order;
    if (order == null) {
      return;
    }
    final OrderStatus? picked = await showModalBottomSheet<OrderStatus>(
      context: context,
      showDragHandle: true,
      builder: (BuildContext context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'تغيير حالة الأوردر',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
              ),
            ),
            for (final OrderStatus status in OrderStatus.values)
              ListTile(
                title: Text(Fmt.orderStatus(status)),
                trailing: status == order.status
                    ? const Icon(Icons.check)
                    : null,
                onTap: () => Navigator.of(context).pop(status),
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (picked == null || !mounted) {
      return;
    }
    final Order updated =
        await AppScope.of(context).orders.updateStatus(order.id, picked);
    if (mounted) {
      setState(() => _order = updated);
    }
  }

  Future<void> _collect() async {
    final Order? order = _order;
    if (order == null) {
      return;
    }
    final PaymentResult? result = await showPaymentSheet(
      context,
      total: order.total,
      alreadyPaid: order.amountPaid,
    );
    if (result == null || !mounted) {
      return;
    }
    final Order updated = await AppScope.of(context).orders.recordPayment(
          order.id,
          state: result.state,
          amountPaid: result.amountPaid,
        );
    if (mounted) {
      setState(() => _order = updated);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('اتسجل ${Fmt.money(result.amountPaid)}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final Order? order = _order;

    return Scaffold(
      appBar: AppBar(
        title: Text(order == null ? 'الأوردر' : 'أوردر #${order.orderNo}'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : (_error != null || order == null)
              ? EmptyState(
                  icon: Icons.error_outline,
                  title: 'مش قادر أفتح الأوردر',
                  subtitle: _error,
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  children: <Widget>[
                    _header(order),
                    const SizedBox(height: 12),
                    _items(order),
                    if (order.prescription != null) ...<Widget>[
                      const SizedBox(height: 12),
                      _prescription(order.prescription!),
                    ],
                    if (order.repair != null) ...<Widget>[
                      const SizedBox(height: 12),
                      _repair(order.repair!),
                    ],
                    if (order.notes.isNotEmpty) ...<Widget>[
                      const SizedBox(height: 12),
                      SurfaceCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            const SectionTitle('ملاحظات'),
                            Text(order.notes),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    _totals(order),
                  ],
                ),
      bottomNavigationBar: order == null
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _changeStatus,
                        icon: const Icon(Icons.flag_outlined),
                        label: const Text('الحالة'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: _collect,
                        icon: const Icon(Icons.payments_outlined),
                        label: Text(
                          order.remaining == 0
                              ? 'مدفوع بالكامل'
                              : 'تحصيل ${Fmt.money(order.remaining)}',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _header(Order order) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  order.customerName,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              StatusPill(
                label: Fmt.orderStatus(order.status),
                color: scheme.primary,
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            order.customerPhone.isEmpty ? 'من غير رقم' : order.customerPhone,
            style: TextStyle(color: scheme.outline, fontSize: 13),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: <Widget>[
              StatusPill(
                label: Fmt.orderType(order.type),
                color: scheme.tertiary,
              ),
              StatusPill(
                label: Fmt.paymentState(order.paymentState),
                color: order.paymentState == PaymentState.paid
                    ? const Color(0xFF15803D)
                    : const Color(0xFFB45309),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Divider(color: scheme.outlineVariant),
          const SizedBox(height: 8),
          Text(
            '${Fmt.dateTime(order.createdAt)} · ${order.createdByName}',
            style: TextStyle(color: scheme.outline, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _items(Order order) {
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionTitle('الأصناف'),
          for (final OrderLine line in order.lines)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(line.description),
                        Text(
                          '${line.quantity} × ${Fmt.money(line.unitPrice)}',
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.outline,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    Fmt.money(line.total),
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _prescription(Prescription prescription) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionTitle('الروشتة'),
          _eyeRow(Fmt.eye(EyeSide.right), prescription.right),
          const SizedBox(height: 8),
          _eyeRow(Fmt.eye(EyeSide.left), prescription.left),
          if (prescription.notes.isNotEmpty) ...<Widget>[
            const SizedBox(height: 10),
            Text(
              prescription.notes,
              style: TextStyle(color: scheme.outline, fontSize: 12),
            ),
          ],
        ],
      ),
    );
  }

  Widget _eyeRow(String label, EyePrescription eye) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SizedBox(
          width: 92,
          child: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
          ),
        ),
        Expanded(child: Text(eye.summary)),
      ],
    );
  }

  Widget _repair(RepairDetails repair) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionTitle('تفاصيل التصليح'),
          _infoRow('نوع النضارة', repair.glassesType),
          _infoRow('العيب', repair.fault),
          if (repair.deliveryDate != null)
            _infoRow('تاريخ التسليم', Fmt.date(repair.deliveryDate!)),
          if (repair.notes.isNotEmpty) _infoRow('ملاحظات', repair.notes),
          const SizedBox(height: 4),
          Text(
            'الفاتورة محسوبة على خدمات التصليح المضافة في الأصناف',
            style: TextStyle(color: scheme.outline, fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(
            width: 92,
            child: Text(
              label,
              style: TextStyle(
                color: Theme.of(context).colorScheme.outline,
                fontSize: 12,
              ),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  Widget _totals(Order order) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return SurfaceCard(
      child: Column(
        children: <Widget>[
          _totalRow('الإجمالي قبل الخصم', Fmt.money(order.subtotal)),
          if (order.discount > 0)
            _totalRow('الخصم', '- ${Fmt.money(order.discount)}'),
          const SizedBox(height: 6),
          Divider(color: scheme.outlineVariant),
          const SizedBox(height: 6),
          _totalRow('الإجمالي', Fmt.money(order.total), bold: true),
          _totalRow('اتدفع', Fmt.money(order.amountPaid)),
          _totalRow(
            'الباقي',
            Fmt.money(order.remaining),
            bold: order.remaining > 0,
            color: order.remaining > 0 ? scheme.error : null,
          ),
        ],
      ),
    );
  }

  Widget _totalRow(
    String label,
    String value, {
    bool bold = false,
    Color? color,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: <Widget>[
          Expanded(child: Text(label)),
          Text(
            value,
            style: TextStyle(
              fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
              fontSize: bold ? 16 : 14,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
