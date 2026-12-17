import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../app/format.dart';
import '../../app/theme.dart';
import '../../data/models/models.dart';
import '../dashboard/dashboard_page.dart';
import '../expenses/expenses_page.dart';
import '../order/order_page.dart';
import '../prices/prices_page.dart';
import '../purchases/purchases_page.dart';
import '../reports/reports_page.dart';
import '../shifts/shifts_page.dart';
import '../stock/stock_entry_page.dart';
import '../team/team_page.dart';
import '../orders/my_orders_page.dart';
import '../orders/orders_page.dart';
import 'app_page.dart';

/// The tablet / desktop shell: sidebar on the right, top bar, and the page
/// area. Below 1000 px the sidebar collapses to an icon rail.
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  AppPage _page = AppPage.dashboard;
  Shift? _shift;
  bool _started = false;
  bool _busy = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started) {
      _started = true;
      // الموظف بيبدأ من إنشاء الطلب، والمشرف من لوحة الإدارة.
      final Staff? staff = AppScope.of(context).session.staff;
      if (staff != null && !staff.isSupervisor) {
        _page = AppPage.order;
      }
      _reloadShift();
    }
  }

  Future<void> _reloadShift() async {
    final Shift shift = await AppScope.of(context).shifts.currentShift();
    if (mounted) {
      setState(() => _shift = shift);
    }
  }

  Future<void> _attend() async {
    if (_busy) {
      return;
    }
    final AppServices services = AppScope.of(context);
    final Staff? staff = services.session.staff;
    if (staff == null) {
      return;
    }

    if (_shift?.isOpen ?? false) {
      _toast('الوردية مفتوحة بالفعل');
      return;
    }

    final TextEditingController controller =
        TextEditingController(text: '500.00');
    final String? value = await showDialog<String>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: const Text('تسجيل حضور'),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(
            labelText: 'رصيد بداية الوردية',
            suffixText: 'ج.م',
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(controller.text),
            child: const Text('بدء الوردية'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (value == null || !mounted) {
      return;
    }

    setState(() => _busy = true);
    try {
      await services.shifts.openShift(
        openingCash: Fmt.parseMoney(value),
        openedBy: staff,
      );
      await _reloadShift();
      if (!mounted) {
        return;
      }
      _toast('الوردية بدأت');
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _signOut() async {
    final AppServices services = AppScope.of(context);
    await services.auth.signOut();
    services.session.setStaff(null);
  }

  Widget _body() {
    final Staff? viewer = AppScope.of(context).session.staff;
    if (viewer != null &&
        !viewer.isSupervisor &&
        _page != AppPage.order &&
        _page != AppPage.myOrders) {
      return OrderPage(onSaved: () {});
    }
    switch (_page) {
      case AppPage.dashboard:
        return DashboardPage(
          shift: _shift,
          onNavigate: (AppPage page) => setState(() => _page = page),
          onShiftChanged: _reloadShift,
        );
      case AppPage.order:
        return OrderPage(onSaved: () => setState(() => _page = AppPage.dashboard));
      case AppPage.orders:
        return const OrdersPage();
      case AppPage.myOrders:
        return const MyOrdersPage();
      case AppPage.shifts:
        return ShiftsPage(onShiftChanged: _reloadShift);
      case AppPage.purchases:
        return const PurchasesPage();
      case AppPage.expenses:
        return const ExpensesPage();
      case AppPage.stock:
        return const StockEntryPage();
      case AppPage.prices:
        return const PricesPage();
      case AppPage.team:
        return const TeamPage();
      case AppPage.reports:
        return const ReportsPage();
    }
  }

  @override
  Widget build(BuildContext context) {
    final Staff? staff = AppScope.of(context).session.staff;

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final bool compact = constraints.maxWidth < 1000;
            return Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                _Sidebar(
                  compact: compact,
                  current: _page,
                  staff: staff,
                  onSelect: (AppPage page) => setState(() => _page = page),
                  onSignOut: _signOut,
                ),
                Expanded(
                  child: Column(
                    children: <Widget>[
                      _TopBar(
                        shift: _shift,
                        pageLabel: pageTitle(_page),
                        busy: _busy,
                        onAttend: _attend,
                      ),
                      Expanded(
                        child: ColoredBox(
                          color: AppColors.canvas,
                          child: _body(),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Sidebar extends StatelessWidget {
  const _Sidebar({
    required this.compact,
    required this.current,
    required this.staff,
    required this.onSelect,
    required this.onSignOut,
  });

  final bool compact;
  final AppPage current;
  final Staff? staff;
  final ValueChanged<AppPage> onSelect;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: compact ? 76 : 244,
      color: AppColors.primaryDark,
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 10),
      child: Column(
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Container(
                height: 38,
                width: 38,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.14),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: const Icon(
                  Icons.visibility_outlined,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              if (!compact) ...<Widget>[
                const SizedBox(width: 10),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'بصار',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      'نقطة بيع النظارات',
                      style: TextStyle(color: Colors.white70, fontSize: 10),
                    ),
                  ],
                ),
              ],
            ],
          ),
          const SizedBox(height: 24),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: <Widget>[
                for (final NavItem item in navItemsFor(
                  staff?.role ?? StaffRole.employee,
                ))
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: _SidebarTile(
                      item: item,
                      compact: compact,
                      selected: current == item.page,
                      onTap: () => onSelect(item.page),
                    ),
                  ),
              ],
            ),
          ),
          _EmployeeBlock(
            compact: compact,
            staff: staff,
            onSignOut: onSignOut,
          ),
        ],
      ),
    );
  }
}

class _SidebarTile extends StatelessWidget {
  const _SidebarTile({
    required this.item,
    required this.compact,
    required this.selected,
    required this.onTap,
  });

  final NavItem item;
  final bool compact;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color color = selected ? Colors.white : Colors.white70;

    return Tooltip(
      message: compact ? item.label : '',
      child: Material(
        color: selected ? const Color(0xFF1C7A63) : Colors.transparent,
        borderRadius: BorderRadius.circular(11),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(11),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 0 : 12,
              vertical: 11,
            ),
            child: Row(
              mainAxisAlignment: compact
                  ? MainAxisAlignment.center
                  : MainAxisAlignment.start,
              children: <Widget>[
                Icon(item.icon, size: 19, color: color),
                if (!compact) ...<Widget>[
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      item.label,
                      style: TextStyle(
                        color: color,
                        fontSize: 13,
                        fontWeight:
                            selected ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.shift,
    required this.pageLabel,
    required this.busy,
    required this.onAttend,
  });

  final Shift? shift;
  final String pageLabel;
  final bool busy;
  final VoidCallback onAttend;

  @override
  Widget build(BuildContext context) {
    final bool open = shift?.isOpen ?? false;

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final bool wide = constraints.maxWidth >= 760;
        final bool narrow = constraints.maxWidth < 520;

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(bottom: BorderSide(color: AppColors.border)),
          ),
          child: Row(
            children: <Widget>[
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    const Text(
                      'بصار',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      pageLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              if (wide) ...<Widget>[
                const SizedBox(width: 16),
                Container(height: 28, width: 1, color: AppColors.border),
                const SizedBox(width: 16),
                Text(
                  Labels.longDate(DateTime.now()),
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
              const SizedBox(width: 8),
              const Spacer(),
              _ShiftPill(open: open, compact: narrow),
              const SizedBox(width: 10),
              OutlinedButton.icon(
                onPressed: busy ? null : onAttend,
                style: OutlinedButton.styleFrom(
                  backgroundColor: Colors.white,
                  side: const BorderSide(color: AppColors.border),
                  minimumSize: const Size(0, 40),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                ),
                icon: const Icon(Icons.access_time, size: 16),
                label: Text(
                  wide ? 'تسجيل الحضور' : 'حضور',
                  style: const TextStyle(fontSize: 12),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ShiftPill extends StatelessWidget {
  const _ShiftPill({required this.open, this.compact = false});

  final bool open;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final Color color = open ? AppColors.success : AppColors.textMuted;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: open ? const Color(0xFFE7F4EC) : AppColors.canvas,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            height: 7,
            width: 7,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          if (!compact) ...<Widget>[
            const SizedBox(width: 6),
            Text(
              open ? 'الوردية مفتوحة' : 'الوردية مقفولة',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// The signed-in employee, sitting at the bottom of the sidebar.
class _EmployeeBlock extends StatelessWidget {
  const _EmployeeBlock({
    required this.compact,
    required this.staff,
    required this.onSignOut,
  });

  final bool compact;
  final Staff? staff;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final String initial =
        (staff?.name.isNotEmpty ?? false) ? staff!.name.substring(0, 1) : '؟';

    final Widget avatar = CircleAvatar(
      radius: 15,
      backgroundColor: Colors.white.withOpacity(0.18),
      child: Text(
        initial,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: compact
          ? Column(
              children: <Widget>[
                avatar,
                IconButton(
                  tooltip: 'تسجيل الخروج',
                  onPressed: onSignOut,
                  icon: const Icon(
                    Icons.logout,
                    size: 15,
                    color: Colors.white70,
                  ),
                ),
              ],
            )
          : Row(
              children: <Widget>[
                avatar,
                const SizedBox(width: 9),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        staff?.name ?? '',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        staff == null ? '' : Fmt.role(staff!.role),
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'تسجيل الخروج',
                  visualDensity: VisualDensity.compact,
                  onPressed: onSignOut,
                  icon: const Icon(
                    Icons.logout,
                    size: 15,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
    );
  }
}
