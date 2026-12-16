import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/app_scope.dart';
import '../../app/exports.dart';
import '../../app/format.dart';
import '../../app/theme.dart';
import '../../app/widgets.dart';
import '../../data/models/models.dart';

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
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text('التقارير', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 2),
          Text(
            'تقرير اليوم والكشف الشهري',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final Widget daily = _dailyCard();
              final Widget monthly = _monthlyCard();
              if (constraints.maxWidth < 900) {
                return Column(
                  children: <Widget>[
                    daily,
                    const SizedBox(height: 16),
                    monthly,
                  ],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(child: daily),
                  const SizedBox(width: 16),
                  Expanded(child: monthly),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _dailyCard() {
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionTitle(
            'تقرير اليوم',
            subtitle: 'ملخص الحركة وإيصال حراري',
          ),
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
                  child: LinearProgressIndicator(),
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  _row('عدد الأوردرات', '${report.orderCount}'),
                  _row('إجمالي المبيعات', Fmt.money(report.revenue)),
                  _row('المحصّل', Fmt.money(report.collected)),
                  _row('المصروفات', Fmt.money(report.expenses)),
                  _row(
                    'الصافي',
                    Fmt.money(report.collected - report.expenses),
                    bold: true,
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () => _exportDaily(report),
                      icon: const Icon(Icons.receipt_long, size: 18),
                      label: const Text('تصدير إيصال حراري'),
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

  Widget _monthlyCard() {
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SectionTitle(
            'الكشف الشهري الشامل',
            subtitle: Labels.month(DateTime.now()),
          ),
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
                  child: LinearProgressIndicator(),
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: _figure(
                          'إجمالي المبيعات',
                          Fmt.money(summary.revenue),
                          AppColors.primary,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _figure(
                          'المصروفات',
                          Fmt.money(summary.expenses),
                          AppColors.danger,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: _figure(
                          'صافي الربح',
                          Fmt.money(summary.profit),
                          AppColors.success,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _figure(
                          'عدد الأوردرات',
                          '${summary.orderCount}',
                          AppColors.warning,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => _exportMonthly(summary),
                      icon: const Icon(Icons.table_view_outlined, size: 18),
                      label: const Text('تصدير CSV'),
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

  Widget _figure(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.07),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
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
              fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
