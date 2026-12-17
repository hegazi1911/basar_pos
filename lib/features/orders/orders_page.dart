import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../app/format.dart';
import '../../app/theme.dart';
import '../../app/widgets.dart';
import '../../data/models/models.dart';

/// الطلبات: every order in one list, filterable, with the workshop state and
/// the promised date, and a detail sheet that moves the order along.
class OrdersPage extends StatefulWidget {
  const OrdersPage({super.key});

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

enum _Filter { today, lab, ready, delivered, all }

class _OrdersPageState extends State<OrdersPage> {
  Future<List<Order>>? _orders;
  _Filter _filter = _Filter.today;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started) {
      _started = true;
      _load();
    }
  }

  void _load() {
    final Staff? staff = AppScope.of(context).session.staff;
    if (staff == null) {
      return;
    }
    setState(() {
      _orders = AppScope.of(context).orders.listOrders(viewer: staff);
    });
  }

  bool _isToday(DateTime at) {
    final DateTime now = DateTime.now();
    return at.year == now.year && at.month == now.month && at.day == now.day;
  }

  bool _inLab(Order order) =>
      order.status == OrderStatus.labOrdered ||
      order.status == OrderStatus.labReceived ||
      order.status == OrderStatus.inProgress;

  bool _matches(Order order) {
    switch (_filter) {
      case _Filter.today:
        return _isToday(order.createdAt);
      case _Filter.lab:
        return _inLab(order);
      case _Filter.ready:
        return order.status == OrderStatus.ready;
      case _Filter.delivered:
        return order.status == OrderStatus.delivered;
      case _Filter.all:
        return true;
    }
  }

  /// متأخر: التاريخ الموعود عدّى والأوردر لسه ما اتسلمش. محسوب، مش مخزّن.
  bool _isLate(Order order) {
    final DateTime? promised = order.promisedAt;
    if (promised == null ||
        order.status == OrderStatus.delivered ||
        order.status == OrderStatus.cancelled) {
      return false;
    }
    final DateTime now = DateTime.now();
    final DateTime end = DateTime(now.year, now.month, now.day);
    return promised.isBefore(end);
  }

  Future<void> _openDetail(Order order) async {
    final Order? updated = await showDialog<Order>(
      context: context,
      builder: (BuildContext context) => _OrderDetailDialog(order: order),
    );
    if (updated != null && mounted) {
      _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(28, 24, 28, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _header(),
          const SizedBox(height: 16),
          FutureBuilder<List<Order>>(
            future: _orders,
            builder: (
              BuildContext context,
              AsyncSnapshot<List<Order>> snapshot,
            ) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: LinearProgressIndicator(minHeight: 2),
                );
              }
              if (snapshot.hasError) {
                return SurfaceCard(
                  padding: const EdgeInsets.all(22),
                  child: Text(
                    'مش قادر أجيب الطلبات: ${snapshot.error}',
                    style: const TextStyle(color: AppColors.danger),
                  ),
                );
              }
              final List<Order> all = snapshot.data ?? const <Order>[];
              final List<Order> shown =
                  all.where(_matches).toList(growable: false);
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  _filters(all),
                  const SizedBox(height: 16),
                  _table(shown),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _header() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'الطلبات',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              SizedBox(height: 3),
              Text(
                'متابعة الأوردر من الاستلام لحد التسليم، وحالة المعمل',
                style: TextStyle(fontSize: 11, color: AppColors.textMuted),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        OutlinedButton.icon(
          onPressed: _load,
          style: OutlinedButton.styleFrom(
            backgroundColor: Colors.white,
            side: const BorderSide(color: AppColors.border),
            minimumSize: const Size(0, 42),
          ),
          icon: const Icon(Icons.refresh, size: 18),
          label: const Text('تحديث'),
        ),
      ],
    );
  }

  Widget _filters(List<Order> all) {
    int count(bool Function(Order) test) => all.where(test).length;
    final List<({_Filter value, String label, int count})> options =
        <({_Filter value, String label, int count})>[
      (
        value: _Filter.today,
        label: 'اليوم',
        count: count((Order order) => _isToday(order.createdAt)),
      ),
      (value: _Filter.lab, label: 'في المعمل', count: count(_inLab)),
      (
        value: _Filter.ready,
        label: 'جاهز',
        count: count((Order order) => order.status == OrderStatus.ready),
      ),
      (
        value: _Filter.delivered,
        label: 'تم التسليم',
        count: count((Order order) => order.status == OrderStatus.delivered),
      ),
      (value: _Filter.all, label: 'الكل', count: all.length),
    ];

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: <Widget>[
        for (final ({_Filter value, String label, int count}) option
            in options)
          ChoiceChip(
            selected: _filter == option.value,
            onSelected: (_) => setState(() => _filter = option.value),
            label: Text('${option.label} · ${option.count}'),
            labelStyle: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: _filter == option.value
                  ? AppColors.primary
                  : AppColors.textPrimary,
            ),
            selectedColor: AppColors.primarySoft,
            backgroundColor: Colors.white,
            side: BorderSide(
              color: _filter == option.value
                  ? AppColors.primary
                  : AppColors.border,
            ),
            showCheckmark: false,
          ),
      ],
    );
  }

  Widget _table(List<Order> orders) {
    if (orders.isEmpty) {
      return const SurfaceCard(
        padding: EdgeInsets.all(22),
        child: EmptyState(
          icon: Icons.receipt_long_outlined,
          title: 'مفيش أوردرات في الفلتر ده',
          subtitle: 'غيّر الفلتر أو أنشئ طلب جديد',
        ),
      );
    }

    return SurfaceCard(
      padding: const EdgeInsets.all(22),
      child: AppTable(
        headers: const <String>[
          'الأوردر',
          'العميل',
          'النوع',
          'الحالة',
          'التسليم',
          'الإجمالي',
          'الباقي',
          '',
        ],
        flexes: const <int>[2, 4, 2, 3, 3, 2, 2, 2],
        alignments: const <TextAlign>[
          TextAlign.start,
          TextAlign.start,
          TextAlign.start,
          TextAlign.start,
          TextAlign.start,
          TextAlign.end,
          TextAlign.end,
          TextAlign.end,
        ],
        rows: <List<Widget>>[
          for (final Order order in orders)
            <Widget>[
              Text(
                '#${order.orderNo}',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(order.customerName),
                  if (order.customerPhone.isNotEmpty)
                    Text(
                      order.customerPhone,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textMuted,
                      ),
                    ),
                ],
              ),
              Text(Fmt.orderType(order.type)),
              StatusPill(
                label: Fmt.orderStatus(order.status),
                color: statusColor(order.status),
                icon: statusIcon(order.status),
              ),
              _promisedCell(order),
              Text(Fmt.money(order.total)),
              Text(
                order.remaining == 0 ? '—' : Fmt.money(order.remaining),
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: order.remaining == 0
                      ? AppColors.textMuted
                      : AppColors.danger,
                ),
              ),
              TextButton(
                onPressed: () => _openDetail(order),
                child: const Text('تفاصيل'),
              ),
            ],
        ],
      ),
    );
  }

  Widget _promisedCell(Order order) {
    final DateTime? promised = order.promisedAt;
    if (promised == null) {
      return const Text('—', style: TextStyle(color: AppColors.textMuted));
    }
    final bool late = _isLate(order);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          Fmt.date(promised),
          style: TextStyle(
            fontWeight: late ? FontWeight.w700 : FontWeight.w400,
            color: late ? AppColors.danger : AppColors.textPrimary,
          ),
        ),
        if (late)
          const Text(
            'متأخر',
            style: TextStyle(fontSize: 11, color: AppColors.danger),
          ),
      ],
    );
  }
}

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
class _OrderDetailDialog extends StatefulWidget {
  const _OrderDetailDialog({required this.order});

  final Order order;

  @override
  State<_OrderDetailDialog> createState() => _OrderDetailDialogState();
}

class _OrderDetailDialogState extends State<_OrderDetailDialog> {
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
