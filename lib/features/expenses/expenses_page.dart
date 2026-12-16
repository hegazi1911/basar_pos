import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../app/format.dart';
import '../../app/theme.dart';
import '../../app/widgets.dart';
import '../../data/models/models.dart';
import 'expense_dialog.dart';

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
  final List<String> _categories = List<String>.of(Labels.expenseCategories);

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
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'المصروفات',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'كل مصروفات الشهر في مكان واحد',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              FilledButton.icon(
                onPressed: addExpense,
                icon: const Icon(Icons.add, size: 18),
                label: const Text('إضافة مصروف'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              ChoiceChip(
                label: const Text('الكل'),
                selected: _filter == 'الكل',
                onSelected: (_) => setState(() => _filter = 'الكل'),
              ),
              for (final String category in _categories)
                ChoiceChip(
                  label: Text(category),
                  selected: _filter == category,
                  onSelected: (_) => setState(() => _filter = category),
                ),
              ActionChip(
                avatar: const Icon(Icons.add, size: 16),
                label: const Text('تصنيف جديد'),
                onPressed: _addCategory,
              ),
            ],
          ),
          const SizedBox(height: 16),
          FutureBuilder<List<Expense>>(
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
              final int total = visible.fold<int>(
                0,
                (int sum, Expense expense) => sum + expense.amount,
              );

              return SurfaceCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    SectionTitle(
                      'سجل المصروفات',
                      subtitle: '${visible.length} مصروف · '
                          'الإجمالي ${Fmt.money(total)}',
                    ),
                    if (snapshot.connectionState == ConnectionState.waiting)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 20),
                        child: LinearProgressIndicator(),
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
                        flexes: const <int>[4, 2, 2, 2, 2],
                        rows: <List<Widget>>[
                          for (final Expense expense in visible)
                            <Widget>[
                              Text(expense.description),
                              StatusPill(
                                label: expense.category,
                                color: AppColors.primary,
                              ),
                              Text(
                                Fmt.money(expense.amount),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(Fmt.date(expense.date)),
                              Text(expense.enteredByName),
                            ],
                        ],
                      ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
