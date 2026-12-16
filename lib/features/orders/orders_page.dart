import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../app/format.dart';
import '../../app/widgets.dart';
import '../../data/models/models.dart';
import 'order_detail_page.dart';

/// The orders list. What it contains comes from the repository: an employee
/// gets their own orders, a supervisor gets every order.
class OrdersPage extends StatefulWidget {
  const OrdersPage({super.key, this.title = 'الطلبات'});

  final String title;

  @override
  State<OrdersPage> createState() => OrdersPageState();
}

class OrdersPageState extends State<OrdersPage> {
  Future<List<Order>>? _orders;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _orders ??= _load();
  }

  Future<List<Order>> _load() {
    final AppServices services = AppScope.of(context);
    final Staff staff = services.session.staff!;
    return services.orders.listOrders(viewer: staff);
  }

  void refresh() {
    setState(() => _orders = _load());
  }

  Future<void> _open(Order order) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => OrderDetailPage(orderId: order.id),
      ),
    );
    if (mounted) {
      refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Order>>(
      future: _orders,
      builder: (BuildContext context, AsyncSnapshot<List<Order>> snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return EmptyState(
            icon: Icons.error_outline,
            title: 'مش قادر أحمّل الطلبات',
            subtitle: '${snapshot.error}',
          );
        }
        final List<Order> orders = snapshot.data ?? const <Order>[];
        if (orders.isEmpty) {
          return RefreshIndicator(
            onRefresh: () async => refresh(),
            child: ListView(
              children: const <Widget>[
                SizedBox(height: 80),
                EmptyState(
                  icon: Icons.receipt_long_outlined,
                  title: 'مفيش طلبات لسه',
                  subtitle: 'ابدأ أوردر جديد من التاب التاني',
                ),
              ],
            ),
          );
        }

        final int todayCount = orders
            .where((Order order) => _isToday(order.createdAt))
            .length;

        return RefreshIndicator(
          onRefresh: () async => refresh(),
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            itemCount: orders.length + 1,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (BuildContext context, int index) {
              if (index == 0) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text(
                    '${orders.length} أوردر · $todayCount النهاردة',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.outline,
                      fontSize: 12,
                    ),
                  ),
                );
              }
              final Order order = orders[index - 1];
              return _OrderCard(order: order, onTap: () => _open(order));
            },
          ),
        );
      },
    );
  }

  static bool _isToday(DateTime value) {
    final DateTime now = DateTime.now();
    return value.year == now.year &&
        value.month == now.month &&
        value.day == now.day;
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order, required this.onTap});

  final Order order;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return SurfaceCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  order.customerName,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
              ),
              Text(
                '#${order.orderNo}',
                style: TextStyle(color: scheme.outline, fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '${Fmt.orderType(order.type)} · ${order.itemCount} صنف · '
            '${Fmt.time(order.createdAt)}',
            style: TextStyle(color: scheme.outline, fontSize: 12),
          ),
          const SizedBox(height: 10),
          Row(
            children: <Widget>[
              StatusPill(
                label: Fmt.orderStatus(order.status),
                color: _statusColor(scheme, order.status),
              ),
              const SizedBox(width: 6),
              StatusPill(
                label: Fmt.paymentState(order.paymentState),
                color: order.paymentState == PaymentState.paid
                    ? const Color(0xFF15803D)
                    : const Color(0xFFB45309),
              ),
              const Spacer(),
              Text(
                Fmt.money(order.total),
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static Color _statusColor(ColorScheme scheme, OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return const Color(0xFFB45309);
      case OrderStatus.inProgress:
        return scheme.primary;
      case OrderStatus.ready:
        return const Color(0xFF7C3AED);
      case OrderStatus.delivered:
        return const Color(0xFF15803D);
      case OrderStatus.cancelled:
        return scheme.error;
    }
  }
}
