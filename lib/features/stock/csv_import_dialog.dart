import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../app/format.dart';
import '../../app/theme.dart';

/// Imports stock batches from pasted CSV.
///
/// There is no file picker plugin in this build, so the button opens this
/// dialog: paste the rows, one batch per line, and the app adds them. Expected
/// columns: المورد,الموديل,الفئة,الكمية,سعر الشراء
Future<int?> showCsvImportDialog(BuildContext context) {
  return showDialog<int>(
    context: context,
    builder: (BuildContext context) => const _CsvImportDialog(),
  );
}

class _CsvImportDialog extends StatefulWidget {
  const _CsvImportDialog();

  @override
  State<_CsvImportDialog> createState() => _CsvImportDialogState();
}

class _CsvImportDialogState extends State<_CsvImportDialog> {
  final TextEditingController _csv = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _csv.dispose();
    super.dispose();
  }

  Future<void> _import() async {
    final List<String> lines = _csv.text
        .split('\n')
        .map((String line) => line.trim())
        .where((String line) => line.isNotEmpty)
        .toList(growable: false);
    if (lines.isEmpty) {
      setState(() => _error = 'الصق سطور الـ CSV الأول');
      return;
    }

    setState(() {
      _busy = true;
      _error = null;
    });

    final AppServices services = AppScope.of(context);
    int added = 0;
    int skipped = 0;
    try {
      for (final String line in lines) {
        final List<String> cells = line.split(',').map((String cell) => cell.trim()).toList();
        if (cells.length < 5) {
          skipped++;
          continue;
        }
        final int quantity = int.tryParse(cells[3]) ?? 0;
        final int unitCost = Fmt.parseMoney(cells[4]);
        if (quantity <= 0) {
          skipped++;
          continue;
        }
        await services.stock.addBatch(
          supplier: cells[0],
          model: cells[1],
          category: cells[2],
          quantity: quantity,
          unitCost: unitCost,
          discount: 0,
        );
        added++;
      }
      if (!mounted) {
        return;
      }
      if (added == 0) {
        setState(() {
          _busy = false;
          _error = 'مفيش سطور صالحة. الصيغة: المورد,الموديل,الفئة,الكمية,سعر الشراء';
        });
        return;
      }
      if (skipped > 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('اتخطى $skipped سطر مش مظبوط')),
        );
      }
      Navigator.of(context).pop(added);
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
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
                      'استيراد CSV',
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
              const SizedBox(height: 6),
              const Text(
                'كل سطر دفعة: المورد,الموديل,الفئة,الكمية,سعر الشراء',
                style: TextStyle(fontSize: 12, color: AppColors.textMuted),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _csv,
                minLines: 6,
                maxLines: 10,
                style: const TextStyle(fontSize: 13, height: 1.6),
                decoration: const InputDecoration(
                  hintText: 'النيل للبصريات,RB2140,إطارات,12,1200\n'
                      'ميديكا لينز,بلو كت,عدسات,40,240',
                  alignLabelWithHint: true,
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
                onPressed: _busy ? null : _import,
                child: Text(_busy ? 'جاري الاستيراد...' : 'استيراد الدفعات'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
