import 'package:flutter/material.dart';

import '../../app/format.dart';
import '../../app/theme.dart';

class ExpenseInput {
  const ExpenseInput({
    required this.description,
    required this.category,
    required this.amount,
  });

  final String description;
  final String category;
  final int amount;
}

Future<ExpenseInput?> showExpenseDialog(
  BuildContext context, {
  List<String> categories = Labels.expenseCategories,
}) {
  return showDialog<ExpenseInput>(
    context: context,
    builder: (BuildContext context) =>
        _ExpenseDialog(categories: categories),
  );
}

class _ExpenseDialog extends StatefulWidget {
  const _ExpenseDialog({required this.categories});

  final List<String> categories;

  @override
  State<_ExpenseDialog> createState() => _ExpenseDialogState();
}

class _ExpenseDialogState extends State<_ExpenseDialog> {
  final TextEditingController _description = TextEditingController();
  final TextEditingController _amount = TextEditingController();
  late String _category = widget.categories.first;
  String? _error;

  @override
  void dispose() {
    _description.dispose();
    _amount.dispose();
    super.dispose();
  }

  void _save() {
    final String description = _description.text.trim();
    final int amount = Fmt.parseMoney(_amount.text);
    if (description.isEmpty) {
      setState(() => _error = 'اكتب بيان المصروف');
      return;
    }
    if (amount <= 0) {
      setState(() => _error = 'اكتب مبلغ صحيح');
      return;
    }
    Navigator.of(context).pop(
      ExpenseInput(description: description, category: _category, amount: amount),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  const Expanded(
                    child: Text(
                      'إضافة مصروف',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close, size: 20),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _description,
                decoration: const InputDecoration(labelText: 'البيان'),
              ),
              const SizedBox(height: 12),
              const Text(
                'التصنيف',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textMuted,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  for (final String category in widget.categories)
                    ChoiceChip(
                      label: Text(category),
                      selected: _category == category,
                      onSelected: (_) => setState(() => _category = category),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _amount,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'المبلغ',
                  suffixText: 'ج.م',
                ),
              ),
              if (_error != null) ...<Widget>[
                const SizedBox(height: 10),
                Text(
                  _error!,
                  style: const TextStyle(color: AppColors.danger, fontSize: 12),
                ),
              ],
              const SizedBox(height: 18),
              FilledButton(onPressed: _save, child: const Text('حفظ المصروف')),
            ],
          ),
        ),
      ),
    );
  }
}
