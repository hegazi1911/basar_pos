import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../app/format.dart';
import '../../app/theme.dart';
import '../../app/widgets.dart';
import '../../data/models/models.dart';

/// إدارة الأسعار: one card with the price list and the add action.
class PricesPage extends StatefulWidget {
  const PricesPage({super.key});

  @override
  State<PricesPage> createState() => _PricesPageState();
}

class _PricesPageState extends State<PricesPage> {
  Future<List<PriceEntry>>? _prices;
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
    setState(() {
      _prices = AppScope.of(context).prices.list();
    });
  }

  Future<void> _addItem() async {
    final _PriceInput? input = await showDialog<_PriceInput>(
      context: context,
      builder: (BuildContext context) => const _PriceDialog(),
    );
    if (input == null || !mounted) {
      return;
    }
    await AppScope.of(context).prices.add(
          classification: input.classification,
          name: input.name,
          salePrice: input.price,
          category: input.category,
        );
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('اتضاف البند بالسعر الجديد')),
    );
    _load();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(28, 24, 28, 28),
      child: SurfaceCard(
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
                        'إدارة الأسعار',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      SizedBox(height: 3),
                      Text(
                        'أسعار البيع لكل بند وآخر تحديث ليها',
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
                  onPressed: _addItem,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(0, 42),
                  ),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('إضافة بند وتسعيره'),
                ),
              ],
            ),
            const SizedBox(height: 20),
            FutureBuilder<List<PriceEntry>>(
              future: _prices,
              builder: (
                BuildContext context,
                AsyncSnapshot<List<PriceEntry>> snapshot,
              ) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: LinearProgressIndicator(minHeight: 2),
                  );
                }
                final List<PriceEntry> entries =
                    snapshot.data ?? const <PriceEntry>[];
                if (entries.isEmpty) {
                  return const EmptyState(
                    icon: Icons.sell_outlined,
                    title: 'مفيش بنود مسعرة',
                  );
                }
                return AppTable(
                  headers: const <String>[
                    'الفئة',
                    'البند',
                    'سعر البيع',
                    'التصنيف',
                    'آخر تحديث',
                  ],
                  flexes: const <int>[2, 4, 2, 3, 3],
                  rows: <List<Widget>>[
                    for (final PriceEntry entry in entries)
                      <Widget>[
                        Text(entry.classification),
                        Text(
                          entry.name,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          Num2.withCurrency(entry.salePrice),
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(entry.category),
                        Text(Clock.listDate(entry.updatedAt)),
                      ],
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _PriceInput {
  const _PriceInput({
    required this.classification,
    required this.name,
    required this.price,
    required this.category,
  });

  final String classification;
  final String name;
  final int price;
  final String category;
}

class _PriceDialog extends StatefulWidget {
  const _PriceDialog();

  @override
  State<_PriceDialog> createState() => _PriceDialogState();
}

class _PriceDialogState extends State<_PriceDialog> {
  final TextEditingController _name = TextEditingController();
  final TextEditingController _price = TextEditingController();
  final TextEditingController _category = TextEditingController();
  String _classification = Labels.priceClassifications.first;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    _category.dispose();
    super.dispose();
  }

  void _save() {
    final String name = _name.text.trim();
    final int price = Fmt.parseMoney(_price.text);
    if (name.isEmpty) {
      setState(() => _error = 'اكتب اسم البند');
      return;
    }
    if (price <= 0) {
      setState(() => _error = 'اكتب سعر صحيح');
      return;
    }
    Navigator.of(context).pop(
      _PriceInput(
        classification: _classification,
        name: name,
        price: price,
        category: _category.text.trim(),
      ),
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
                      'إضافة بند وتسعيره',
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
                controller: _name,
                decoration: const InputDecoration(labelText: 'اسم البند'),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  for (final String classification
                      in Labels.priceClassifications)
                    ChoiceChip(
                      label: Text(classification),
                      selected: _classification == classification,
                      onSelected: (_) =>
                          setState(() => _classification = classification),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _category,
                decoration: const InputDecoration(
                  labelText: 'التصنيف داخل الفئة',
                  hintText: 'مثال: رجالي، بلو كت',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _price,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'سعر البيع',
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
              FilledButton(onPressed: _save, child: const Text('حفظ')),
            ],
          ),
        ),
      ),
    );
  }
}
