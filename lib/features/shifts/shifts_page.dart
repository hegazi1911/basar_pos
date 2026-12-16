import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../app/format.dart';
import '../../app/theme.dart';
import '../../app/widgets.dart';
import '../../data/models/models.dart';

class ShiftsPage extends StatefulWidget {
  const ShiftsPage({super.key, required this.onShiftChanged});

  final Future<void> Function() onShiftChanged;

  @override
  State<ShiftsPage> createState() => _ShiftsPageState();
}

class _ShiftsPageState extends State<ShiftsPage> {
  Future<List<Shift>>? _shifts;
  bool _started = false;
  bool _closing = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started) {
      _started = true;
      _load();
    }
  }

  void _load() {
    setState(() => _shifts = AppScope.of(context).shifts.history());
  }

  Future<void> _close(Shift shift) async {
    if (_closing) {
      return;
    }
    setState(() => _closing = true);
    try {
      await AppScope.of(context).shifts.closeShift();
      await widget.onShiftChanged();
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('اتقفلت وردية ${shift.openedByName}')),
      );
      _load();
    } finally {
      if (mounted) {
        setState(() => _closing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'إدارة اليومية',
            style: Theme.of(context)
                .textTheme
                .titleLarge
                ?.copyWith(fontSize: 26, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 2),
          Text(
            'عهدة البداية والرصيد المتوقع لكل وردية',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 16),
          FutureBuilder<List<Shift>>(
            future: _shifts,
            builder: (
              BuildContext context,
              AsyncSnapshot<List<Shift>> snapshot,
            ) {
              final List<Shift> shifts = snapshot.data ?? const <Shift>[];
              return SurfaceCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const SectionTitle('الورديات'),
                    if (snapshot.connectionState == ConnectionState.waiting)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 20),
                        child: LinearProgressIndicator(),
                      )
                    else if (shifts.isEmpty)
                      const EmptyState(
                        icon: Icons.schedule_outlined,
                        title: 'مفيش ورديات مسجلة',
                      )
                    else
                      AppTable(
                        headers: const <String>[
                          'الدور',
                          'الموظف',
                          'وقت البدء',
                          'عهدة البداية',
                          'الرصيد المتوقع',
                          'الحالة',
                        ],
                        flexes: const <int>[1, 3, 3, 2, 2, 3],
                        rows: <List<Widget>>[
                          for (final Shift shift in shifts)
                            <Widget>[
                              Text('${shift.sessionNo}'),
                              Text(shift.openedByName),
                              Text(Fmt.dateTime(shift.openedAt)),
                              Text(Fmt.money(shift.openingCash)),
                              Text(
                                Fmt.money(shift.expectedBalance),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              shift.isOpen
                                  ? Row(
                                      children: <Widget>[
                                        const StatusPill(
                                          label: 'مفتوحة',
                                          color: AppColors.success,
                                        ),
                                        const SizedBox(width: 8),
                                        TextButton(
                                          onPressed: _closing
                                              ? null
                                              : () => _close(shift),
                                          child: const Text('إغلاق الوردية'),
                                        ),
                                      ],
                                    )
                                  : StatusPill(
                                      label: 'مقفولة · '
                                          '${Fmt.time(shift.closedAt ?? shift.openedAt)}',
                                      color: AppColors.textMuted,
                                    ),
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
