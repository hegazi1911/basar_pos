import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../app/format.dart';
import '../../app/theme.dart';
import '../../app/widgets.dart';
import '../../data/models/models.dart';
import 'order_detail_dialog.dart';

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
      builder: (BuildContext context) => OrderDetailDialog(order: order),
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
