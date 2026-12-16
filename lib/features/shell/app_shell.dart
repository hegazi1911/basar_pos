import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../app/format.dart';
import '../../app/theme.dart';
import '../../app/widgets.dart';
import '../../data/models/models.dart';
import '../dashboard/dashboard_page.dart';
import '../expenses/expenses_page.dart';
import '../order/order_page.dart';
import '../prices/prices_page.dart';
import '../reports/reports_page.dart';
import '../shifts/shifts_page.dart';
import '../stock/stock_entry_page.dart';
import '../team/team_page.dart';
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
      setState(() => _busy = true);
      try {
        await services.shifts.closeShift();
        await _reloadShift();
        if (!mounted) {
          return;
        }
        _toast('اتقفلت الوردية');
      } finally {
        if (mounted) {
          setState(() => _busy = false);
        }
      }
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
    switch (_page) {
      case AppPage.dashboard:
        return DashboardPage(
          shift: _shift,
          onNavigate: (AppPage page) => setState(() => _page = page),
          onShiftChanged: _reloadShift,
        );
      case AppPage.order:
        return OrderPage(onSaved: () => setState(() => _page = AppPage.dashboard));
      case AppPage.shifts:
        return ShiftsPage(onShiftChanged: _reloadShift);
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
                  onSelect: (AppPage page) => setState(() => _page = page),
                ),
                Expanded(
                  child: Column(
                    children: <Widget>[
                      _TopBar(
                        shift: _shift,
                        staff: staff,
                        busy: _busy,
                        onAttend: _attend,
                        onSignOut: _signOut,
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
    required this.onSelect,
  });

  final bool compact;
  final AppPage current;
  final ValueChanged<AppPage> onSelect;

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
                for (final NavItem item in navItems)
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
          if (!compact)
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text(
                'نسخة تجريبية · بيانات وهمية',
                style: TextStyle(color: Colors.white54, fontSize: 10),
              ),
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
        color: selected ? Colors.white.withOpacity(0.14) : Colors.transparent,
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
    required this.staff,
    required this.busy,
    required this.onAttend,
    required this.onSignOut,
  });

  final Shift? shift;
  final Staff? staff;
  final bool busy;
  final VoidCallback onAttend;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final bool open = shift?.isOpen ?? false;
    final String initial =
        (staff?.name.isNotEmpty ?? false) ? staff!.name.substring(0, 1) : '؟';

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double width = constraints.maxWidth;
        final bool showShiftPill = width >= 880;
        final bool showEmployeeName = width >= 720;

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(bottom: BorderSide(color: AppColors.border)),
          ),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    const Text(
                      'بصار',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      staff?.branchName ?? '',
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
              if (showShiftPill)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 10),
                  child: StatusPill(
                    label: open ? 'الوردية مفتوحة' : 'الوردية مقفولة',
                    color: open ? AppColors.success : AppColors.textMuted,
                    icon: open ? Icons.lock_open : Icons.lock_outline,
                  ),
                ),
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 10),
                child: FilledButton.icon(
                  onPressed: busy ? null : onAttend,
                  icon: const Icon(Icons.access_time, size: 16),
                  label: Text(open ? 'انصراف' : 'حضور'),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    CircleAvatar(
                      radius: 13,
                      backgroundColor: AppColors.primary,
                      child: Text(
                        initial,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (showEmployeeName) ...<Widget>[
                      const SizedBox(width: 8),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 120),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Text(
                              staff?.name ?? '',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              staff == null ? '' : Fmt.role(staff!.role),
                              style: const TextStyle(
                                fontSize: 10,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              IconButton(
                tooltip: 'تسجيل الخروج',
                onPressed: onSignOut,
                icon: const Icon(Icons.logout, size: 18),
              ),
            ],
          ),
        );
      },
    );
  }
}
