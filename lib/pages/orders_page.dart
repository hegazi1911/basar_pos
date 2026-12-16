import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../format.dart';

/// Order list. Row level security decides what "the list" means per role.
class OrdersPage extends StatefulWidget {
  const OrdersPage({super.key});

  @override
  State<OrdersPage> createState() => OrdersPageState();
}

class OrdersPageState extends State<OrdersPage> {
  late Future<List<dynamic>> _orders;

  @override
  void initState() {
    super.initState();
    _orders = _fetchOrders();
  }

  Future<List<dynamic>> _fetchOrders() {
    return Supabase.instance.client
        .from('orders')
        .select(
          'id, order_no, customer_name, customer_phone, type, status, '
          'total, payment_state, created_at',
        )
        .order('created_at', ascending: false)
        .limit(100);
  }

  /// Called by the shell after a new order is created.
  void refresh() {
    setState(() {
      _orders = _fetchOrders();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<dynamic>>(
      future: _orders,
      builder: (
        BuildContext context,
        AsyncSnapshot<List<dynamic>> snapshot,
      ) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return _ErrorView(
            message: '${snapshot.error}',
            onRetry: refresh,
          );
        }

        final List<dynamic> orders = snapshot.data ?? <dynamic>[];
        if (orders.isEmpty) {
          return RefreshIndicator(
            onRefresh: () async => refresh(),
            child: ListView(
              children: const <Widget>[
                SizedBox(height: 120),
                Center(child: Text('No orders yet')),
                SizedBox(height: 12),
                Center(child: Text('Use "New order" to add the first one.')),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () async => refresh(),
          child: ListView.separated(
            padding: const EdgeInsets.only(bottom: 96),
            itemCount: orders.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (BuildContext context, int index) {
              final dynamic order = orders[index];
              return ListTile(
                title: Text(
                  '${order['customer_name'] ?? 'Walk-in'}'
                  '  #${order['order_no'] ?? ''}',
                ),
                subtitle: Text(
                  '${Format.label(order['type'])} - '
                  '${Format.label(order['status'])} - '
                  '${Format.label(order['payment_state'])}\n'
                  '${order['customer_phone'] ?? ''}  '
                  '${Format.dateTime(order['created_at'])}',
                ),
                isThreeLine: true,
                trailing: Text(
                  Format.money(order['total']),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const Text('Could not load orders'),
            const SizedBox(height: 8),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            OutlinedButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }
}
