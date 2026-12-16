import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../app/format.dart';
import '../../data/models/models.dart';
import '../orders/orders_page.dart';
import '../pos/pos_page.dart';
import '../supervisor/supervisor_page.dart';

/// The shell around the two (or three) main tabs. An employee gets the orders
/// list and the POS flow; a supervisor gets the same plus the supervisor area.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  final GlobalKey<OrdersPageState> _ordersKey = GlobalKey<OrdersPageState>();
  final GlobalKey<PosPageState> _posKey = GlobalKey<PosPageState>();

  int _index = 0;

  void _onOrderSaved() {
    _posKey.currentState?.reset();
    setState(() => _index = 0);
    _ordersKey.currentState?.refresh();
  }

  Future<void> _signOut() async {
    final AppServices services = AppScope.of(context);
    await services.auth.signOut();
    services.session.setStaff(null);
  }

  @override
  Widget build(BuildContext context) {
    final AppServices services = AppScope.of(context);
    final Staff? staff = services.session.staff;
    if (staff == null) {
      return const SizedBox.shrink();
    }

    final List<Widget> tabs = <Widget>[
      OrdersPage(key: _ordersKey),
      PosPage(key: _posKey, onSaved: _onOrderSaved),
      if (staff.isSupervisor) const SupervisorPage(),
    ];

    final int index = _index >= tabs.length ? 0 : _index;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Text('بصار'),
            Text(
              '${staff.branchName} · ${staff.name} · ${Fmt.role(staff.role)}',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: Theme.of(context).colorScheme.outline,
              ),
            ),
          ],
        ),
        actions: <Widget>[
          IconButton(
            tooltip: 'تسجيل الخروج',
            onPressed: _signOut,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: IndexedStack(index: index, children: tabs),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (int value) => setState(() => _index = value),
        destinations: <NavigationDestination>[
          const NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'الطلبات',
          ),
          const NavigationDestination(
            icon: Icon(Icons.point_of_sale_outlined),
            selectedIcon: Icon(Icons.point_of_sale),
            label: 'أوردر جديد',
          ),
          if (staff.isSupervisor)
            const NavigationDestination(
              icon: Icon(Icons.insights_outlined),
              selectedIcon: Icon(Icons.insights),
              label: 'الإشراف',
            ),
        ],
      ),
    );
  }
}
