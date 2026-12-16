import 'dart:ui' show PathMetric;

import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../app/format.dart';
import '../../app/theme.dart';
import '../../app/widgets.dart';
import '../../data/models/models.dart';
import 'expense_dialog.dart';

/// المصروفات: one card with the filter chips, the add button and the table.
class ExpensesPage extends StatefulWidget {
  const ExpensesPage({super.key, this.autoOpenDialog = false});

  final bool autoOpenDialog;

  @override
  State<ExpensesPage> createState() => ExpensesPageState();
}

class ExpensesPageState extends State<ExpensesPage> {
  Future<List<Expense>>? _expenses;
  bool _started = false;
  String _filter = 'الكل';
  final List<String> _categories = <String>[
    'إيجار',
    'كهرباء',
    'صيانة',
    'تسويق',
    'أخرى',
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started) {
      _started = true;
      _load();
      if (widget.autoOpenDialog) {
        WidgetsBinding.instance.addPostFrameCallback((_) => addExpense());
      }
    }
  }

  void _load() {
    setState(() {
      _expenses = AppScope.of(context).expenses.list();
    });
  }

  Future<void> addExpense() async {
    final ExpenseInput? input = await showExpenseDialog(
      context,
      categories: _categories,
    );
    if (input == null || !mounted) {
      return;
    }
    final Staff? staff = AppScope.of(context).session.staff;
    if (staff == null) {
      return;
    }
    await AppScope.of(context).expenses.add(
          description: input.description,
          category: input.category,
          amount: input.amount,
          enteredBy: staff,
        );
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('اتسجل المصروف')),
    );
    _load();
  }

  Future<void> _addCategory() async {
    final TextEditingController controller = TextEditingController();
    final String? value = await showDialog<String>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: const Text('تصنيف جديد'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'اسم التصنيف'),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(controller.text.trim()),
            child: const Text('إضافة'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (value == null || value.isEmpty || !mounted) {
      return;
    }
    setState(() {
      if (!_categories.contains(value)) {
        _categories.add(value);
      }
      _filter = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(28, 24, 28, 28),
      child: FutureBuilder<List<Expense>>(
        future: _expenses,
        builder: (
          BuildContext context,
          AsyncSnapshot<List<Expense>> snapshot,
        ) {
          final List<Expense> all = snapshot.data ?? const <Expense>[];
          final List<Expense> visible = _filter == 'الكل'
              ? all
              : all
                  .where((Expense expense) => expense.category == _filter)
                  .toList(growable: false);

          return SurfaceCard(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'المصروفات',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          SizedBox(height: 3),
                          Text(
                            'سجل ومتابعة المصروفات اليومية',
                            style: TextStyle(
                              fontSize: 11,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    FilledButton.icon(
                      onPressed: addExpense,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(0, 42),
                      ),
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('إضافة مصروف'),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                const Text(
                  'تصنيفات المصروفات',
                  style: TextStyle(fontSize: 11, color: AppColors.textMuted),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    _filterChip('الكل'),
                    for (final String category in _categories)
                      _filterChip(category),
                    _DashedChip(
                      label: 'تصنيف جديد',
                      onTap: _addCategory,
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                if (snapshot.connectionState == ConnectionState.waiting)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: LinearProgressIndicator(minHeight: 2),
                  )
                else if (visible.isEmpty)
                  const EmptyState(
                    icon: Icons.receipt_long_outlined,
                    title: 'مفيش مصروفات في التصنيف ده',
                  )
                else
                  AppTable(
                    headers: const <String>[
                      'البيان',
                      'التصنيف',
                      'المبلغ',
                      'التاريخ',
                      'بواسطة',
                    ],
                    flexes: const <int>[4, 2, 2, 3, 2],
                    rows: <List<Widget>>[
                      for (final Expense expense in visible)
                        <Widget>[
                          Text(
                            expense.description,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(expense.category),
                          Text(
                            Num2.withCurrency(expense.amount),
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(Clock.listDate(expense.date)),
                          Text(expense.enteredByName),
                        ],
                    ],
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _filterChip(String label) {
    final bool selected = _filter == label;
    return Material(
      color: selected ? AppColors.primarySoft : Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: () => setState(() => _filter = label),
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.border,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              color: selected ? AppColors.primary : AppColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

/// The "تصنيف جديد" chip with a dashed outline.
class _DashedChip extends StatelessWidget {
  const _DashedChip({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _DashedBorderPainter(
        color: AppColors.textMuted.withOpacity(0.6),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const Icon(Icons.add, size: 14, color: AppColors.textMuted),
              const SizedBox(width: 5),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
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

class _DashedBorderPainter extends CustomPainter {
  const _DashedBorderPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    final Path path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Offset.zero & size,
          const Radius.circular(20),
        ),
      );

    for (final PathMetric metric in path.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        final double next = distance + 4;
        canvas.drawPath(
          metric.extractPath(distance, next.clamp(0, metric.length)),
          paint,
        );
        distance = next + 3;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorderPainter oldDelegate) =>
      oldDelegate.color != color;
}
