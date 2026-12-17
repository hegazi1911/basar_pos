import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../app/format.dart';
import '../../app/theme.dart';
import '../../app/widgets.dart';
import '../../data/models/models.dart';
import 'csv_import_dialog.dart';

/// إدخال المخزون: the batch form, the stock levels and the latest batches.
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

  int get _total => _quantityValue * Fmt.parseMoney(_unitCost.text);

  void _toast(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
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
            discount: 0,
          );
      if (!mounted) {
        return;
      }
      _toast('اتضافت الدفعة للمخزون');
      _supplier.clear();
      _model.clear();
      _quantity.clear();
      _unitCost.clear();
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

  Future<void> _importCsv() async {
    final int? added = await showCsvImportDialog(context);
    if (added == null || !mounted) {
      return;
    }
    _toast('اتضافت $added دفعة من ملف CSV');
    _load();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(28, 24, 28, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final Widget form = _entryCard();
              final Widget status = _statusCard();
              if (constraints.maxWidth < 980) {
                return Column(
                  children: <Widget>[
                    form,
                    const SizedBox(height: 18),
                    status,
                  ],
                );
              }
              return IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Expanded(flex: 55, child: form),
                    const SizedBox(width: 18),
                    Expanded(flex: 45, child: status),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 18),
          _batchesCard(),
        ],
      ),
    );
  }

  Widget _entryCard() {
    return SurfaceCard(
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const Text(
            'إدخال دفعة مخزون',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 3),
          const Text(
            'سجّل اللي وصل من المورد النهاردة',
            style: TextStyle(fontSize: 11, color: AppColors.textMuted),
          ),
          const SizedBox(height: 16),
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
          const SizedBox(height: 14),
          Row(
            children: <Widget>[
              const Expanded(
                child: Text(
                  'إجمالي الدفعة',
                  style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                ),
              ),
              Text(
                Num2.withCurrency(_total),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: <Widget>[
              Expanded(
                flex: 2,
                child: FilledButton.icon(
                  onPressed: _saving ? null : _addBatch,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                  ),
                  icon: const Icon(Icons.inventory_2_outlined, size: 18),
                  label: const Text('إضافة الدفعة للمخزون'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _saving ? null : _importCsv,
                  icon: const Icon(Icons.upload_file_outlined, size: 18),
                  label: const Text('استيراد CSV'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statusCard() {
    return SurfaceCard(
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const Text(
            'حالة المخزون',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 3),
          const Text(
            'الكمية المتاحة من كل فئة',
            style: TextStyle(fontSize: 11, color: AppColors.textMuted),
          ),
          const SizedBox(height: 16),
          FutureBuilder<List<StockLevel>>(
            future: _levels,
            builder: (
              BuildContext context,
              AsyncSnapshot<List<StockLevel>> snapshot,
            ) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: LinearProgressIndicator(minHeight: 2),
                );
              }
              final List<StockLevel> levels =
                  snapshot.data ?? const <StockLevel>[];
              final List<StockLevel> low = levels
                  .where((StockLevel level) => level.isLow)
                  .toList(growable: false);

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  for (final StockLevel level in levels)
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
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              Text(
                                '${level.quantity} / ${level.capacity}',
                                style: TextStyle(
                                  fontSize: 11,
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
                  if (low.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 10),
                    Row(
                      children: <Widget>[
                        const Icon(
                          Icons.warning_amber_rounded,
                          size: 16,
                          color: AppColors.danger,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'مخزون قليل: '
                            '${low.map((StockLevel level) => level.category).join(' · ')}',
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.danger,
                            ),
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
    );
  }

  Widget _batchesCard() {
    return SurfaceCard(
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const Text(
            'أحدث دفعات الإدخال',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 16),
          FutureBuilder<List<StockBatch>>(
            future: _batches,
            builder: (
              BuildContext context,
              AsyncSnapshot<List<StockBatch>> snapshot,
            ) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: LinearProgressIndicator(minHeight: 2),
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
                      Text(batch.category),
                      Text('${batch.itemCount}'),
                      Text(
                        Num2.withCurrency(batch.totalCost),
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      Text(Clock.listDate(batch.receivedAt)),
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
