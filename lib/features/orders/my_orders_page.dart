import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../app/format.dart';
import '../../app/theme.dart';
import '../../app/widgets.dart';
import '../../data/models/models.dart';
import 'order_detail_dialog.dart';

/// أوردراتى: the orders this employee created, newest first, read-only.
/// The supervisor has الطلبات with the status buttons; this one is for the
/// person at the counter who needs to answer a customer who comes back.
class MyOrdersPage extends StatefulWidget {
  const MyOrdersPage({super.key});

  @override
  State<MyOrdersPage> createState() => _MyOrdersPageState();
}

class _MyOrdersPageState extends State<MyOrdersPage> {
  Future<List<Order>>? _orders;
  bool _todayOnly = true;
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
      _orders = AppScope.of(context)
          .orders
          .listOrders(viewer: staff)
          .then((List<Order> all) => all
              .where((Order order) => order.createdById == staff.id)
              .toList(growable: false));
    });
  }

  bool _isToday(DateTime at) {
    final DateTime now = DateTime.now();
    return at.year == now.year && at.month == now.month && at.day == now.day;
  }

  Future<void> _open(Order order) async {
    await showDialog<Order>(
      context: context,
      builder: (BuildContext context) =>
          OrderDetailDialog(order: order, readOnly: true),
    );
    if (mounted) {
      _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(28, 24, 28, 28),
      child: FutureBuilder<List<Order>>(
        future: _orders,
        builder: (BuildContext context, AsyncSnapshot<List<Order>> snapshot) {
          final List<Order> all = snapshot.data ?? const <Order>[];
          final List<Order> today =
              all.where((Order order) => _isToday(order.createdAt)).toList();
          final List<Order> shown = _todayOnly ? today : all;
          final int collected =
              today.fold<int>(0, (int sum, Order o) => sum + o.amountPaid);

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              _header(today.length, collected),
              const SizedBox(height: 16),
              if (snapshot.connectionState == ConnectionState.waiting)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: LinearProgressIndicator(minHeight: 2),
                )
              else if (snapshot.hasError)
                SurfaceCard(
                  padding: const EdgeInsets.all(22),
                  child: Text(
                    'مش قادر أجيب أوردراتك: ${snapshot.error}',
                    style: const TextStyle(color: AppColors.danger),
                  ),
                )
              else ...<Widget>[
                _filters(all.length, today.length),
                const SizedBox(height: 16),
                _table(shown),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _header(int todayCount, int collected) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'أوردراتى',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              SizedBox(height: 3),
              Text(
                'الأوردرات اللي عملتها، وتقدر تراجع أي واحد منها',
                style: TextStyle(fontSize: 11, color: AppColors.textMuted),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        // النهاردة: محسوبة من الأوردرات نفسها.
        StatusPill(
          label: 'النهاردة $todayCount أوردر · محصل ${Fmt.money(collected)}',
          color: AppColors.primary,
          icon: Icons.today_outlined,
        ),
      ],
    );
  }

  Widget _filters(int totalCount, int todayCount) {
    return Wrap(
      spacing: 8,
      children: <Widget>[
        ChoiceChip(
          selected: _todayOnly,
          onSelected: (_) => setState(() => _todayOnly = true),
          label: Text('النهاردة · $todayCount'),
          labelStyle: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: _todayOnly ? AppColors.primary : AppColors.textPrimary,
          ),
          selectedColor: AppColors.primarySoft,
          backgroundColor: Colors.white,
          side: BorderSide(
            color: _todayOnly ? AppColors.primary : AppColors.border,
          ),
          showCheckmark: false,
        ),
        ChoiceChip(
          selected: !_todayOnly,
          onSelected: (_) => setState(() => _todayOnly = false),
          label: Text('الكل · $totalCount'),
          labelStyle: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: !_todayOnly ? AppColors.primary : AppColors.textPrimary,
          ),
          selectedColor: AppColors.primarySoft,
          backgroundColor: Colors.white,
          side: BorderSide(
            color: !_todayOnly ? AppColors.primary : AppColors.border,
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
          title: 'مفيش أوردرات',
          subtitle: 'أول ما تعمل أوردر هيظهر هنا',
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
              Text(
                order.promisedAt == null
                    ? '—'
                    : Fmt.date(order.promisedAt!),
              ),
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
                onPressed: () => _open(order),
                child: const Text('تفاصيل'),
              ),
            ],
        ],
      ),
    );
  }
}
