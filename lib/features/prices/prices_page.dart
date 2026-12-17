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

  Future<void> _edit(PriceEntry entry) async {
    final _PriceInput? input = await showDialog<_PriceInput>(
      context: context,
      builder: (BuildContext context) => _PriceDialog(entry: entry),
    );
    if (input == null || !mounted) {
      return;
    }
    try {
      await AppScope.of(context).prices.update(
            id: entry.id,
            classification: input.classification,
            name: input.name,
            salePrice: input.price,
            category: input.category,
          );
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('اتعدل سعر ${input.name}')),
      );
      _load();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('مش قادر أعدل السعر: $error')),
        );
      }
    }
  }

  Future<void> _delete(PriceEntry entry) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text(
          'حذف البند',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
        ),
        content: Text(
          'هيتشال «${entry.name}» من قايمة الأسعار والمخزون نهائي. '
          'الأوردرات القديمة بتحتفظ بسعرها، لكن البند نفسه مش هيرجع. '
          'متأكد؟',
          style: const TextStyle(fontSize: 13, height: 1.7),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) {
      return;
    }
    try {
      await AppScope.of(context).prices.remove(entry.id);
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('اتمسح ${entry.name} من القايمة')),
      );
      _load();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$error')),
        );
      }
    }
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
                    '',
                  ],
                  flexes: const <int>[2, 4, 2, 3, 3, 2],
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
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            IconButton(
                              onPressed: () => _edit(entry),
                              tooltip: 'تعديل السعر',
                              visualDensity: VisualDensity.compact,
                              icon: const Icon(
                                Icons.edit_outlined,
                                size: 18,
                                color: AppColors.primary,
                              ),
                            ),
                            IconButton(
                              onPressed: () => _delete(entry),
                              tooltip: 'حذف البند',
                              visualDensity: VisualDensity.compact,
                              icon: const Icon(
                                Icons.delete_outline,
                                size: 18,
                                color: AppColors.danger,
                              ),
                            ),
                          ],
                        ),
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
  const _PriceDialog({this.entry});

  /// When set the dialog edits that record instead of adding a new one.
  final PriceEntry? entry;

  @override
  State<_PriceDialog> createState() => _PriceDialogState();
}

class _PriceDialogState extends State<_PriceDialog> {
  late final TextEditingController _name =
      TextEditingController(text: widget.entry?.name ?? '');
  late final TextEditingController _price = TextEditingController(
    text: widget.entry == null ? '' : '${widget.entry!.salePrice ~/ 100}',
  );
  late final TextEditingController _category =
      TextEditingController(text: widget.entry?.category ?? '');
  late String _classification =
      widget.entry?.classification ?? Labels.priceClassifications.first;
  String? _error;

  bool get _editing => widget.entry != null;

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
                  Expanded(
                    child: Text(
                      _editing ? 'تعديل السعر' : 'إضافة بند وتسعيره',
                      style: const TextStyle(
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
              FilledButton(
                onPressed: _save,
                child: Text(_editing ? 'حفظ التعديل' : 'حفظ'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
