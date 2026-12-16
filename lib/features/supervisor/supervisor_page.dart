import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../app/format.dart';
import '../../app/widgets.dart';
import '../../data/models/models.dart';
import '../orders/orders_page.dart';

/// The supervisor area: today's numbers on top, every order below, and the
/// places the next increments will fill.
class SupervisorPage extends StatefulWidget {
  const SupervisorPage({super.key});

  @override
  State<SupervisorPage> createState() => _SupervisorPageState();
}

class _SupervisorPageState extends State<SupervisorPage> {
  Future<SalesSummary>? _summary;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _summary ??= AppScope.of(context).orders.summaryForDay(DateTime.now());
  }

  void _refresh() {
    setState(() {
      _summary = AppScope.of(context).orders.summaryForDay(DateTime.now());
    });
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return Column(
      children: <Widget>[
        FutureBuilder<SalesSummary>(
          future: _summary,
          builder: (
            BuildContext context,
            AsyncSnapshot<SalesSummary> snapshot,
          ) {
            final SalesSummary? summary = snapshot.data;
            return Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const SectionTitle('النهاردة'),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: _StatCard(
                          label: 'المبيعات',
                          value: summary == null
                              ? '...'
                              : Fmt.money(summary.revenue),
                          color: scheme.primary,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _StatCard(
                          label: 'اتحصل',
                          value: summary == null
                              ? '...'
                              : Fmt.money(summary.collected),
                          color: const Color(0xFF15803D),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: _StatCard(
                          label: 'عدد الأوردات',
                          value: summary == null
                              ? '...'
                              : '${summary.orderCount}',
                          color: scheme.tertiary,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _StatCard(
                          label: 'مستنية / شغال عليها',
                          value: summary == null
                              ? '...'
                              : '${summary.pendingCount}',
                          color: const Color(0xFFB45309),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SectionTitle(
                    'كل الطلبات',
                    trailing: IconButton(
                      onPressed: _refresh,
                      icon: const Icon(Icons.refresh, size: 20),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
        const Expanded(child: OrdersPage()),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}
