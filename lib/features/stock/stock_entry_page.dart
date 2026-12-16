import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../app/format.dart';
import '../../app/theme.dart';
import '../../app/widgets.dart';
import '../../data/models/models.dart';

class StockEntryPage extends StatefulWidget {
  const StockEntryPage({super.key});

  @override
  State<StockEntryPage> createState() => _StockEntryPageState();
}

class _StockEntryPageState extends State<StockEntryPage> {
  final TextEditingController _supplier = TextEditingController();
  final TextEditingController _model = TextEditingController();
  final TextEditingController _quantity = TextEditingController();
  final TextEditingController _unitCost = TextEditingController();
  final TextEditingController _discount = TextEditingController();

  String _category = Labels.stockCategories.first;
  Future<List<StockLevel>>? _levels;
  Future<List<StockBatch>>? _batches;
  bool _started = false;
  bool _saving = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started) {
      _started = true;
      _load();
    }
  }

  @override
  void dispose() {
    _supplier.dispose();
    _model.dispose();
    _quantity.dispose();
    _unitCost.dispose();
    _discount.dispose();
    super.dispose();
  }

  void _load() {
    final AppServices services = AppScope.of(context);
    setState(() {
      _levels = services.stock.levels();
      _batches = services.stock.batches();
    });
  }

  int get _quantityValue => int.tryParse(_quantity.text.trim()) ?? 0;

  int get _total {
    final int value =
        (_quantityValue * Fmt.parseMoney(_unitCost.text)) -
            Fmt.parseMoney(_discount.text);
    return value < 0 ? 0 : value;
  }

  Future<void> _addBatch() async {
    if (_saving) {
      return;
    }
    if (_supplier.text.trim().isEmpty || _model.text.trim().isEmpty) {
      _toast('اكتب اسم المورد والموديل');
      return;
    }
    if (_quantityValue <= 0) {
      _toast('اكتب كمية صحيحة');
      return;
    }

    setState(() => _saving = true);
    try {
      await AppScope.of(context).stock.addBatch(
            supplier: _supplier.text.trim(),
            model: _model.text.trim(),
            category: _category,
            quantity: _quantityValue,
            unitCost: Fmt.parseMoney(_unitCost.text),
            discount: Fmt.parseMoney(_discount.text),
          );
      if (!mounted) {
        return;
      }
      _toast('اتضافت الدفعة للمخزون');
      _supplier.clear();
      _model.clear();
      _quantity.clear();
      _unitCost.clear();
      _discount.clear();
      _load();
    } catch (error) {
      if (mounted) {
        _toast('مش قادر أضيف الدفعة: $error');
      }
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'إدخال المخزون',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 2),
          Text(
            'تسجيل دفعة جديدة وحالة المخزون',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final Widget form = _entryCard();
              final Widget status = _statusCard();
              if (constraints.maxWidth < 980) {
                return Column(
                  children: <Widget>[
                    form,
                    const SizedBox(height: 16),
                    status,
                  ],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(flex: 5, child: form),
                  const SizedBox(width: 16),
                  Expanded(flex: 4, child: status),
                ],
              );
            },
          ),
          const SizedBox(height: 16),
          _batchesCard(),
        ],
      ),
    );
  }

  Widget _entryCard() {
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionTitle('دفعة جديدة'),
          TextField(
            controller: _supplier,
            decoration: const InputDecoration(
              labelText: 'اسم المورد أو الجهة',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _model,
            decoration: const InputDecoration(labelText: 'الموديل'),
          ),
          const SizedBox(height: 12),
          InputDecorator(
            decoration: const InputDecoration(labelText: 'الفئة'),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _category,
                isDense: true,
                isExpanded: true,
                items: <DropdownMenuItem<String>>[
                  for (final String category in Labels.stockCategories)
                    DropdownMenuItem<String>(
                      value: category,
                      child: Text(category),
                    ),
                ],
                onChanged: (String? value) {
                  if (value != null) {
                    setState(() => _category = value);
                  }
                },
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              Expanded(
                child: TextField(
                  controller: _quantity,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'الكمية'),
                  onChanged: (_) => setState(() {}),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _unitCost,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'سعر الشراء',
                    suffixText: 'ج.م',
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _discount,
            keyboardType:
                const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'خصم على الدفعة',
              suffixText: 'ج.م',
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 14),
          Row(
            children: <Widget>[
              const Expanded(
                child: Text(
                  'إجمالي الدفعة',
                  style: TextStyle(color: AppColors.textMuted, fontSize: 13),
                ),
              ),
              Text(
                Fmt.money(_total),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _saving ? null : _addBatch,
              icon: const Icon(Icons.inventory_2_outlined, size: 18),
              label: const Text('إضافة الدفعة للمخزون'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusCard() {
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionTitle('حالة المخزون'),
          FutureBuilder<List<StockLevel>>(
            future: _levels,
            builder: (
              BuildContext context,
              AsyncSnapshot<List<StockLevel>> snapshot,
            ) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: LinearProgressIndicator(),
                );
              }
              final List<StockLevel> levels =
                  snapshot.data ?? const <StockLevel>[];
              final List<StockLevel> low = levels
                  .where((StockLevel level) => level.isLow)
                  .toList(growable: false);

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  for (final StockLevel level in levels) ...<Widget>[
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 7),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              Expanded(
                                child: Text(
                                  level.category,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              Text(
                                '${level.quantity} / ${level.capacity}',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: level.isLow
                                      ? AppColors.danger
                                      : AppColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: LinearProgressIndicator(
                              value: level.ratio,
                              minHeight: 7,
                              backgroundColor: AppColors.border,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                level.isLow
                                    ? AppColors.danger
                                    : AppColors.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  if (low.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.danger.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: <Widget>[
                          const Icon(
                            Icons.warning_amber_rounded,
                            size: 18,
                            color: AppColors.danger,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'مخزون قليل: '
                              '${low.map((StockLevel level) => level.category).join(' · ')}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.danger,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _batchesCard() {
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionTitle('أحدث دفعات الإدخال'),
          FutureBuilder<List<StockBatch>>(
            future: _batches,
            builder: (
              BuildContext context,
              AsyncSnapshot<List<StockBatch>> snapshot,
            ) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: LinearProgressIndicator(),
                );
              }
              final List<StockBatch> batches =
                  snapshot.data ?? const <StockBatch>[];
              if (batches.isEmpty) {
                return const EmptyState(
                  icon: Icons.inventory_2_outlined,
                  title: 'مفيش دفعات لسه',
                );
              }
              return AppTable(
                headers: const <String>[
                  'رقم الدفعة',
                  'الفئة',
                  'عدد الأصناف',
                  'إجمالي المبلغ',
                  'وقت الإدخال',
                ],
                flexes: const <int>[2, 2, 2, 3, 3],
                rows: <List<Widget>>[
                  for (final StockBatch batch in batches)
                    <Widget>[
                      Text(batch.batchNo),
                      StatusPill(
                        label: batch.category,
                        color: AppColors.primary,
                      ),
                      Text('${batch.itemCount}'),
                      Text(
                        Fmt.money(batch.totalCost),
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      Text(Fmt.dateTime(batch.receivedAt)),
                    ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
