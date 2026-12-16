import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../app/format.dart';
import '../../app/theme.dart';
import '../../app/widgets.dart';
import '../../data/models/models.dart';

/// المشتريات: every stock batch that came into the shop, with what it cost.
class PurchasesPage extends StatefulWidget {
  const PurchasesPage({super.key});

  @override
  State<PurchasesPage> createState() => _PurchasesPageState();
}

class _PurchasesPageState extends State<PurchasesPage> {
  Future<List<StockBatch>>? _batches;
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
      _batches = AppScope.of(context).stock.batches(limit: 50);
    });
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(28, 24, 28, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'المشتريات',
            style: Theme.of(context)
                .textTheme
                .titleLarge
                ?.copyWith(fontSize: 26, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            'دفعات المخزون اللي اتشرت من الموردين',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 18),
          FutureBuilder<List<StockBatch>>(
            future: _batches,
            builder: (
              BuildContext context,
              AsyncSnapshot<List<StockBatch>> snapshot,
            ) {
              final List<StockBatch> batches =
                  snapshot.data ?? const <StockBatch>[];
              final int total = batches.fold<int>(
                0,
                (int sum, StockBatch batch) => sum + batch.totalCost,
              );
              final int items = batches.fold<int>(
                0,
                (int sum, StockBatch batch) => sum + batch.itemCount,
              );

              return SurfaceCard(
                padding: const EdgeInsets.all(22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    SectionTitle(
                      'سجل المشتريات',
                      subtitle: '${batches.length} دفعة · $items صنف · '
                          'إجمالي ${Num2.withCurrency(total)}',
                    ),
                    if (snapshot.connectionState == ConnectionState.waiting)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 20),
                        child: LinearProgressIndicator(minHeight: 2),
                      )
                    else if (batches.isEmpty)
                      const EmptyState(
                        icon: Icons.shopping_bag_outlined,
                        title: 'مفيش مشتريات مسجلة',
                      )
                    else
                      AppTable(
                        headers: const <String>[
                          'رقم الدفعة',
                          'المورد',
                          'الموديل',
                          'الفئة',
                          'العدد',
                          'الإجمالي',
                          'التاريخ',
                        ],
                        flexes: const <int>[2, 3, 3, 2, 1, 2, 2],
                        rows: <List<Widget>>[
                          for (final StockBatch batch in batches)
                            <Widget>[
                              Text(batch.batchNo),
                              Text(batch.supplier),
                              Text(batch.model),
                              StatusPill(
                                label: batch.category,
                                color: AppColors.primary,
                              ),
                              Text('${batch.itemCount}'),
                              Text(
                                Num2.withCurrency(batch.totalCost),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(Fmt.date(batch.receivedAt)),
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
