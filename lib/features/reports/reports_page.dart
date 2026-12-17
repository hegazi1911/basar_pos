import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/app_scope.dart';
import '../../app/exports.dart';
import '../../app/format.dart';
import '../../app/theme.dart';
import '../../app/widgets.dart';
import '../../data/models/models.dart';

/// التقارير: an intro card, the two export cards and the month's figures.
class ReportsPage extends StatefulWidget {
  const ReportsPage({super.key});

  @override
  State<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends State<ReportsPage> {
  Future<DailyReport>? _daily;
  Future<MonthlySummary>? _monthly;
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
    final AppServices services = AppScope.of(context);
    final DateTime now = DateTime.now();
    setState(() {
      _daily = services.reports.dailyReport(now);
      _monthly = services.reports.monthlySummary(now);
    });
  }

  Future<void> _exportDaily(DailyReport report) async {
    await Clipboard.setData(
      ClipboardData(text: Exports.dailyReceipt(report)),
    );
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تم نسخ تقرير اليوم')),
    );
  }

  Future<void> _exportMonthly(MonthlySummary summary) async {
    final DateTime now = DateTime.now();
    await Clipboard.setData(
      ClipboardData(text: Exports.monthlyCsv(now, summary)),
    );
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تم نسخ الكشف الشهري كـ CSV')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(28, 24, 28, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            'التقارير',
            style: Theme.of(context)
                .textTheme
                .titleLarge
                ?.copyWith(fontSize: 26, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 18),
          SurfaceCard(
            padding: const EdgeInsets.all(22),
            child: Row(
              children: <Widget>[
                Container(
                  height: 44,
                  width: 44,
                  decoration: const BoxDecoration(
                    color: AppColors.primarySoft,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.insights_outlined,
                    size: 22,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 14),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'كل أرقام فرعك في مكان واحد',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      SizedBox(height: 3),
                      Text(
                        'تقرير اليوم والكشف الشهري وملخص الشهر، كلها محسوبة من '
                        'أوردرات ومصروفات ورواتب الشهر.',
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.textMuted,
                          height: 1.6,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final Widget daily = _dailyCard();
              final Widget monthly = _monthlyCard();
              if (constraints.maxWidth < 900) {
                return Column(
                  children: <Widget>[
                    daily,
                    const SizedBox(height: 18),
                    monthly,
                  ],
                );
              }
              return IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Expanded(child: daily),
                    const SizedBox(width: 18),
                    Expanded(child: monthly),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 18),
          _monthSummaryCard(),
        ],
      ),
    );
  }

  Widget _dailyCard() {
    return SurfaceCard(
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const Text(
            'تقرير اليوم',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 3),
          const Text(
            'ملخص حركة اليوم وإيصال حراري',
            style: TextStyle(fontSize: 11, color: AppColors.textMuted),
          ),
          const SizedBox(height: 16),
          FutureBuilder<DailyReport>(
            future: _daily,
            builder: (
              BuildContext context,
              AsyncSnapshot<DailyReport> snapshot,
            ) {
              final DailyReport? report = snapshot.data;
              if (report == null) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: LinearProgressIndicator(minHeight: 2),
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  _row('عدد الأوردرات', '${report.orderCount}'),
                  _row('إجمالي المبيعات', Num2.withCurrency(report.revenue)),
                  _row('المحصّل', Num2.withCurrency(report.collected)),
                  _row('الآجل', Num2.withCurrency(report.credit)),
                  _row('المصروفات', Num2.withCurrency(report.expenses)),
                  _row('صافي اليوم', Num2.withCurrency(report.net), bold: true),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: () => _exportDaily(report),
                    icon: const Icon(Icons.receipt_long, size: 18),
                    label: const Text('تصدير إيصال حراري'),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _monthlyCard() {
    return SurfaceCard(
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const Text(
            'الكشف الشهري الشامل',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 3),
          Text(
            'كل حركات ${Labels.month(DateTime.now())}',
            style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
          ),
          const SizedBox(height: 16),
          FutureBuilder<MonthlySummary>(
            future: _monthly,
            builder: (
              BuildContext context,
              AsyncSnapshot<MonthlySummary> snapshot,
            ) {
              final MonthlySummary? summary = snapshot.data;
              if (summary == null) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: LinearProgressIndicator(minHeight: 2),
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  _row('عدد الأوردرات', '${summary.orderCount}'),
                  _row('إجمالي المبيعات', Num2.withCurrency(summary.revenue)),
                  _row('المصروفات', Num2.withCurrency(summary.expenses)),
                  _row('الرواتب', Num2.withCurrency(summary.salaries)),
                  _row(
                    'صافي الربح',
                    Num2.withCurrency(summary.profit),
                    bold: true,
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    onPressed: () => _exportMonthly(summary),
                    icon: const Icon(Icons.table_view_outlined, size: 18),
                    label: const Text('تصدير CSV'),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _monthSummaryCard() {
    return SurfaceCard(
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Text(
            'ملخص الشهر',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 3),
          Text(
            Labels.month(DateTime.now()),
            style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
          ),
          const SizedBox(height: 16),
          FutureBuilder<MonthlySummary>(
            future: _monthly,
            builder: (
              BuildContext context,
              AsyncSnapshot<MonthlySummary> snapshot,
            ) {
              final MonthlySummary? summary = snapshot.data;
              if (summary == null) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: LinearProgressIndicator(minHeight: 2),
                );
              }
              return LayoutBuilder(
                builder: (
                  BuildContext context,
                  BoxConstraints constraints,
                ) {
                  final int perRow = constraints.maxWidth >= 760 ? 4 : 2;
                  const double spacing = 12;
                  final double width =
                      (constraints.maxWidth - spacing * (perRow - 1)) /
                          perRow;
                  final List<Widget> figures = <Widget>[
                    _figure(
                      'المبيعات',
                      Num2.withCurrency(summary.revenue),
                      AppColors.primary,
                      width,
                    ),
                    _figure(
                      'المصروفات',
                      Num2.withCurrency(summary.expenses),
                      AppColors.danger,
                      width,
                    ),
                    _figure(
                      'الرواتب',
                      Num2.withCurrency(summary.salaries),
                      AppColors.warning,
                      width,
                    ),
                    _figure(
                      'صافي الربح',
                      Num2.withCurrency(summary.profit),
                      summary.profit >= 0
                          ? AppColors.success
                          : AppColors.danger,
                      width,
                    ),
                  ];
                  return Wrap(
                    spacing: spacing,
                    runSpacing: spacing,
                    children: figures,
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _figure(String label, String value, Color color, double width) {
    return SizedBox(
      width: width,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: color.withOpacity(0.07),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              label,
              style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
            ),
            const SizedBox(height: 6),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String value, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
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
              fontWeight: bold ? FontWeight.w700 : FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
