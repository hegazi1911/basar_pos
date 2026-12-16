import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../app/format.dart';
import '../../app/theme.dart';
import '../../app/widgets.dart';
import '../../data/models/models.dart';
import '../shell/app_page.dart';

class _DashboardData {
  const _DashboardData({required this.report, required this.entries});

  final DailyReport report;
  final List<TransactionEntry> entries;
}

/// نظرة عامة: the four KPIs, the shift, the latest transactions and the
/// shortcuts.
class DashboardPage extends StatefulWidget {
  const DashboardPage({
    super.key,
    required this.shift,
    required this.onNavigate,
    required this.onShiftChanged,
  });

  final Shift? shift;
  final ValueChanged<AppPage> onNavigate;
  final Future<void> Function() onShiftChanged;

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  Future<_DashboardData>? _data;
  bool _started = false;
  bool _closing = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started) {
      _started = true;
      _load();
    }
  }

  void _load() {
    final AppServices services = AppScope.of(context);
    final DateTime today = DateTime.now();
    setState(() {
      _data = Future.wait<Object>(<Future<Object>>[
        services.reports.dailyReport(today),
        services.reports.recentTransactions(limit: 3),
      ]).then((List<Object> values) => _DashboardData(
            report: values[0] as DailyReport,
            entries: values[1] as List<TransactionEntry>,
          ));
    });
  }

  Future<void> _closeShift() async {
    final Shift? shift = widget.shift;
    if (shift == null || !shift.isOpen || _closing) {
      return;
    }
    setState(() => _closing = true);
    try {
      await AppScope.of(context).shifts.closeShift();
      await widget.onShiftChanged();
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('اتقفلت الوردية')),
      );
      _load();
    } finally {
      if (mounted) {
        setState(() => _closing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(28, 24, 28, 28),
      child: FutureBuilder<_DashboardData>(
        future: _data,
        builder: (
          BuildContext context,
          AsyncSnapshot<_DashboardData> snapshot,
        ) {
          final DailyReport? report = snapshot.data?.report;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'نظرة عامة',
                textAlign: TextAlign.start,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 22),
              _kpis(report),
              const SizedBox(height: 18),
              LayoutBuilder(
                builder: (BuildContext context, BoxConstraints constraints) {
                  final Widget shiftCard = _shiftCard();
                  final Widget latest = _latest(snapshot.data?.entries);
                  if (constraints.maxWidth < 1000) {
                    return Column(
                      children: <Widget>[
                        shiftCard,
                        const SizedBox(height: 18),
                        latest,
                      ],
                    );
                  }
                  return IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Expanded(flex: 45, child: shiftCard),
                        const SizedBox(width: 18),
                        Expanded(flex: 55, child: latest),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 18),
              _quickActions(),
            ],
          );
        },
      ),
    );
  }

  Widget _kpis(DailyReport? report) {
    final int net = report == null ? 0 : report.revenue - report.expenses;
    final String today = report?.salesCaption.isNotEmpty ?? false
        ? report!.salesCaption
        : Labels.longDate(DateTime.now());

    final List<Widget> cards = <Widget>[
      KpiCard(
        label: 'صافى اليوم',
        value: Num2.pounds(net),
        icon: Icons.trending_up,
        caption: today,
        accent: AppColors.primary,
      ),
      KpiCard(
        label: 'إجمالى المصروفات',
        value: Num2.pounds(report?.expenses ?? 0),
        icon: Icons.trending_down,
        caption: (report?.expensesCaption.isNotEmpty ?? false)
            ? report!.expensesCaption
            : 'مصروفات اليوم',
        accent: AppColors.danger,
      ),
      KpiCard(
        label: 'المحصّل',
        value: Num2.pounds(report?.collected ?? 0),
        icon: Icons.payments_outlined,
        caption: 'من الأوردرات',
        accent: AppColors.success,
      ),
      KpiCard(
        label: 'عدد الأوردرات',
        value: Num2.count(report?.orderCount ?? 0),
        currency: '',
        icon: Icons.receipt_long_outlined,
        caption: 'أوردر النهاردة',
        accent: AppColors.warning,
      ),
    ];

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final int perRow = constraints.maxWidth >= 1080
            ? 4
            : (constraints.maxWidth >= 640 ? 2 : 1);
        const double spacing = 18;
        final double width =
            (constraints.maxWidth - spacing * (perRow - 1)) / perRow;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: <Widget>[
            for (final Widget card in cards)
              SizedBox(width: width, child: card),
          ],
        );
      },
    );
  }

  Widget _shiftCard() {
    final Shift? shift = widget.shift;
    final bool open = shift?.isOpen ?? false;
    final DateTime openedAt = shift?.openedAt ?? DateTime.now();

    return SurfaceCard(
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                height: 40,
                width: 40,
                decoration: const BoxDecoration(
                  color: AppColors.primarySoft,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.access_time,
                  size: 20,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Text(
                      'إدارة الوردية',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      open
                          ? 'الوردية ${Clock.shiftName(openedAt)} · '
                              'بدأت ${Clock.time(openedAt)}'
                          : 'مفيش وردية مفتوحة',
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: <Widget>[
              Expanded(
                child: _shiftBox(
                  'رصيد بداية الوردية',
                  Num2.pounds(shift?.openingCash ?? 0),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _shiftBox(
                  'الرصيد المتوقع',
                  Num2.withCurrency(shift?.expectedBalance ?? 0),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: open && !_closing ? _closeShift : null,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.danger.withOpacity(0.10),
                foregroundColor: AppColors.danger,
                disabledBackgroundColor: AppColors.canvas,
                disabledForegroundColor: AppColors.textMuted,
              ),
              child: const Text('إغلاق الوردية'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _shiftBox(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF6F8F7),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 10, color: AppColors.textMuted),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _latest(List<TransactionEntry>? entries) {
    return SurfaceCard(
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Expanded(
                child: Text(
                  'أحدث العمليات',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
              ),
              TextButton(
                onPressed: () => widget.onNavigate(AppPage.reports),
                child: const Text('عرض الكل'),
              ),
            ],
          ),
          const Text(
            'آخر الحركات على الصندوق',
            style: TextStyle(fontSize: 11, color: AppColors.textMuted),
          ),
          const SizedBox(height: 14),
          if (entries == null)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: LinearProgressIndicator(minHeight: 2),
            )
          else if (entries.isEmpty)
            const EmptyState(
              icon: Icons.receipt_long_outlined,
              title: 'مفيش عمليات النهاردة',
            )
          else
            for (final TransactionEntry entry in entries) _entryRow(entry),
        ],
      ),
    );
  }

  Widget _entryRow(TransactionEntry entry) {
    final Color color = entry.isIncome ? AppColors.success : AppColors.danger;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: <Widget>[
          Container(
            height: 8,
            width: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  entry.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  Clock.time(entry.at),
                  style: const TextStyle(
                    fontSize: 10,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          Text(
            Labels.signed(entry.amount),
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _quickActions() {
    final List<NavItem> actions = <NavItem>[
      const NavItem(AppPage.purchases, 'المشتريات', Icons.shopping_bag_outlined),
      const NavItem(AppPage.stock, 'إدخال المخزون', Icons.inventory_2_outlined),
      const NavItem(AppPage.expenses, 'إدارة المصروفات', Icons.receipt_long),
      const NavItem(AppPage.team, 'فريق العمل', Icons.groups_outlined),
      const NavItem(AppPage.reports, 'التقارير', Icons.bar_chart),
    ];

    return SurfaceCard(
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Text(
            'إجراءات سريعة',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 2),
          const Text(
            'الوصول السريع إلى مهامك اليومية',
            style: TextStyle(fontSize: 11, color: AppColors.textMuted),
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final int perRow = constraints.maxWidth >= 1020
                  ? 5
                  : (constraints.maxWidth >= 700
                      ? 3
                      : (constraints.maxWidth >= 480 ? 2 : 1));
              const double spacing = 12;
              final double width =
                  (constraints.maxWidth - spacing * (perRow - 1)) / perRow;
              return Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: <Widget>[
                  for (final NavItem action in actions)
                    SizedBox(
                      width: width,
                      child: _ShortcutTile(
                        action: action,
                        onTap: () => widget.onNavigate(action.page),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ShortcutTile extends StatelessWidget {
  const _ShortcutTile({required this.action, required this.onTap});

  final NavItem action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFF6F8F7),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Row(
            children: <Widget>[
              Container(
                height: 34,
                width: 34,
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.10),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(action.icon, size: 17, color: AppColors.primary),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  action.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Directionality(
                textDirection: TextDirection.ltr,
                child: Icon(
                  Icons.chevron_left,
                  size: 16,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
