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
        services.reports.recentTransactions(limit: 6),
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
      padding: const EdgeInsets.all(24),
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
              _kpis(report),
              const SizedBox(height: 16),
              LayoutBuilder(
                builder: (BuildContext context, BoxConstraints constraints) {
                  final Widget shiftCard = _shiftCard();
                  final Widget latest = _latest(snapshot.data?.entries);
                  if (constraints.maxWidth < 1000) {
                    return Column(
                      children: <Widget>[
                        shiftCard,
                        const SizedBox(height: 16),
                        latest,
                      ],
                    );
                  }
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Expanded(flex: 4, child: shiftCard),
                      const SizedBox(width: 16),
                      Expanded(flex: 6, child: latest),
                    ],
                  );
                },
              ),
              const SizedBox(height: 16),
              _quickActions(),
            ],
          );
        },
      ),
    );
  }

  Widget _kpis(DailyReport? report) {
    final int net =
        report == null ? 0 : report.collected - report.expenses;
    final List<Widget> cards = <Widget>[
      KpiCard(
        label: 'صافى اليوم',
        value: report == null ? '...' : Fmt.money(net),
        icon: Icons.trending_up,
        footnote: 'محصّل - مصروفات',
      ),
      KpiCard(
        label: 'إجمالى المصروفات',
        value: report == null ? '...' : Fmt.money(report.expenses),
        icon: Icons.trending_down,
        accent: AppColors.danger,
      ),
      KpiCard(
        label: 'المحصّل',
        value: report == null ? '...' : Fmt.money(report.collected),
        icon: Icons.payments_outlined,
        accent: AppColors.success,
      ),
      KpiCard(
        label: 'عدد الأوردرات',
        value: report == null ? '...' : '${report.orderCount}',
        icon: Icons.receipt_long_outlined,
        accent: AppColors.warning,
      ),
    ];

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final int perRow = constraints.maxWidth >= 1100
            ? 4
            : (constraints.maxWidth >= 620 ? 2 : 1);
        const double spacing = 16;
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

    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SectionTitle(
            'الوردية',
            subtitle: shift == null
                ? null
                : 'بدأت ${Fmt.time(shift.openedAt)} · '
                    '${Labels.shiftDuration(shift.duration)}',
            trailing: StatusPill(
              label: open ? 'مفتوحة' : 'مقفولة',
              color: open ? AppColors.success : AppColors.textMuted,
              icon: open ? Icons.lock_open : Icons.lock_outline,
            ),
          ),
          _shiftRow('رصيد بداية الوردية', Fmt.money(shift?.openingCash ?? 0)),
          const SizedBox(height: 10),
          _shiftRow('المحصّل في الوردية', Fmt.money(shift?.collectedCash ?? 0)),
          const SizedBox(height: 10),
          _shiftRow(
            'الرصيد المتوقع',
            Fmt.money(shift?.expectedBalance ?? 0),
            bold: true,
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: open && !_closing ? _closeShift : null,
              icon: const Icon(Icons.lock_outline, size: 18),
              label: const Text('إغلاق الوردية'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _shiftRow(String label, String value, {bool bold = false}) {
    return Row(
      children: <Widget>[
        Expanded(
          child: Text(
            label,
            style: const TextStyle(fontSize: 13, color: AppColors.textMuted),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: bold ? 16 : 14,
            fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _latest(List<TransactionEntry>? entries) {
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SectionTitle(
            'أحدث العمليات',
            trailing: TextButton(
              onPressed: () => widget.onNavigate(AppPage.reports),
              child: const Text('التقارير'),
            ),
          ),
          if (entries == null)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: LinearProgressIndicator(),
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
    final Color color =
        entry.isIncome ? AppColors.success : AppColors.danger;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: <Widget>[
          Container(
            height: 32,
            width: 32,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(
              entry.isIncome ? Icons.arrow_downward : Icons.arrow_upward,
              size: 16,
              color: color,
            ),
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
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                Text(
                  '${entry.subtitle} · ${Fmt.time(entry.at)}',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          Text(
            Labels.signed(entry.amount),
            style: TextStyle(fontWeight: FontWeight.w700, color: color),
          ),
        ],
      ),
    );
  }

  Widget _quickActions() {
    final List<NavItem> actions = <NavItem>[
      const NavItem(AppPage.order, 'إنشاء طلب', Icons.add_shopping_cart),
      const NavItem(AppPage.expenses, 'تسجيل مصروف', Icons.receipt_long),
      const NavItem(AppPage.stock, 'إدخال مخزون', Icons.inventory_2_outlined),
      const NavItem(AppPage.reports, 'التقارير', Icons.bar_chart),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const SectionTitle('إجراءات سريعة'),
        LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final int perRow = constraints.maxWidth >= 900
                ? 4
                : (constraints.maxWidth >= 520 ? 2 : 1);
            const double spacing = 16;
            final double width =
                (constraints.maxWidth - spacing * (perRow - 1)) / perRow;
            return Wrap(
              spacing: spacing,
              runSpacing: spacing,
              children: <Widget>[
                for (final NavItem action in actions)
                  SizedBox(
                    width: width,
                    child: SurfaceCard(
                      onTap: () => widget.onNavigate(action.page),
                      child: Row(
                        children: <Widget>[
                          Container(
                            height: 40,
                            width: 40,
                            decoration: BoxDecoration(
                              color: AppColors.primarySoft,
                              borderRadius: BorderRadius.circular(11),
                            ),
                            child: Icon(
                              action.icon,
                              size: 20,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              action.label,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const Icon(
                            Icons.chevron_left,
                            size: 18,
                            color: AppColors.textMuted,
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}
