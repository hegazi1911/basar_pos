import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'new_order_page.dart';
import 'orders_page.dart';
import 'stock_page.dart';

/// The app shell: order list, stock list, and a button to create an order.
///
/// Which rows the lists contain is decided by row level security on the
/// server: an employee only gets their own orders, a supervisor gets every
/// order in the store.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final GlobalKey<OrdersPageState> _ordersKey = GlobalKey<OrdersPageState>();
  final SupabaseClient _client = Supabase.instance.client;

  int _tabIndex = 0;
  String _staffName = '';
  String _role = 'employee';

  @override
  void initState() {
    super.initState();
    _loadStaff();
  }

  Future<void> _loadStaff() async {
    final User? user = _client.auth.currentUser;
    if (user == null) {
      return;
    }
    try {
      final dynamic row = await _client
          .from('staff')
          .select('name, role')
          .eq('id', user.id)
          .maybeSingle();
      if (!mounted || row == null) {
        return;
      }
      setState(() {
        _staffName = (row['name'] as String?) ?? '';
        _role = (row['role'] as String?) ?? 'employee';
      });
    } catch (_) {
      // A missing staff row is not fatal: the app still opens, the server
      // simply returns no rows. The README explains creating the row.
    }
  }

  Future<void> _openNewOrder() async {
    final bool? created = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(builder: (_) => const NewOrderPage()),
    );
    if (created == true) {
      _ordersKey.currentState?.refresh();
    }
  }

  Future<void> _signOut() async {
    await _client.auth.signOut();
  }

  @override
  Widget build(BuildContext context) {
    final bool isSupervisor = _role == 'supervisor';

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Text('Basar POS'),
            Text(
              _staffName.isEmpty
                  ? (isSupervisor ? 'Supervisor' : 'Employee')
                  : '$_staffName - ${isSupervisor ? 'Supervisor' : 'Employee'}',
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
        actions: <Widget>[
          IconButton(
            tooltip: 'Sign out',
            onPressed: _signOut,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: IndexedStack(
        index: _tabIndex,
        children: <Widget>[
          OrdersPage(key: _ordersKey),
          const StockPage(),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openNewOrder,
        icon: const Icon(Icons.add),
        label: const Text('New order'),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (int index) =>
            setState(() => _tabIndex = index),
        destinations: const <NavigationDestination>[
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'Orders',
          ),
          NavigationDestination(
            icon: Icon(Icons.inventory_2_outlined),
            selectedIcon: Icon(Icons.inventory_2),
            label: 'Stock',
          ),
        ],
      ),
    );
  }
}
