import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../app/format.dart';
import '../../app/theme.dart';
import '../../app/widgets.dart';
import '../../data/models/models.dart';

class PricesPage extends StatefulWidget {
  const PricesPage({super.key});

  @override
  State<PricesPage> createState() => _PricesPageState();
}

class _PricesPageState extends State<PricesPage> {
  Future<List<PriceEntry>>? _prices;
  bool _started = false;
  String _filter = 'الكل';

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
                      'إدارة الأسعار',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'أسعار البيع لكل بند وآخر تحديث ليها',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              FilledButton.icon(
                onPressed: _addItem,
                icon: const Icon(Icons.add, size: 18),
                label: const Text('إضافة بند وتسعيره'),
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
              for (final String classification in Labels.priceClassifications)
                ChoiceChip(
                  label: Text(classification),
                  selected: _filter == classification,
                  onSelected: (_) =>
                      setState(() => _filter = classification),
                ),
            ],
          ),
          const SizedBox(height: 16),
          FutureBuilder<List<PriceEntry>>(
            future: _prices,
            builder: (
              BuildContext context,
              AsyncSnapshot<List<PriceEntry>> snapshot,
            ) {
              final List<PriceEntry> all =
                  snapshot.data ?? const <PriceEntry>[];
              final List<PriceEntry> visible = _filter == 'الكل'
                  ? all
                  : all
                      .where((PriceEntry entry) =>
                          entry.classification == _filter)
                      .toList(growable: false);

              return SurfaceCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    SectionTitle(
                      'قائمة الأسعار',
                      subtitle: '${visible.length} بند',
                    ),
                    if (snapshot.connectionState == ConnectionState.waiting)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 20),
                        child: LinearProgressIndicator(),
                      )
                    else if (visible.isEmpty)
                      const EmptyState(
                        icon: Icons.sell_outlined,
                        title: 'مفيش بنود في التصنيف ده',
                      )
                    else
                      AppTable(
                        headers: const <String>[
                          'البند',
                          'التصنيف',
                          'سعر البيع',
                          'آخر تحديث',
                        ],
                        flexes: const <int>[4, 2, 2, 2],
                        rows: <List<Widget>>[
                          for (final PriceEntry entry in visible)
                            <Widget>[
                              Text(entry.name),
                              StatusPill(
                                label: entry.classification,
                                color: AppColors.primary,
                              ),
                              Text(
                                Fmt.money(entry.salePrice),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(Fmt.date(entry.updatedAt)),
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

class _PriceInput {
  const _PriceInput({
    required this.classification,
    required this.name,
    required this.price,
  });

  final String classification;
  final String name;
  final int price;
}

class _PriceDialog extends StatefulWidget {
  const _PriceDialog();

  @override
  State<_PriceDialog> createState() => _PriceDialogState();
}

class _PriceDialogState extends State<_PriceDialog> {
  final TextEditingController _name = TextEditingController();
  final TextEditingController _price = TextEditingController();
  String _classification = Labels.priceClassifications.first;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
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
