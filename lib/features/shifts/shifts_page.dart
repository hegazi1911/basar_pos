import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../app/format.dart';
import '../../app/theme.dart';
import '../../app/widgets.dart';
import '../../data/models/models.dart';

/// إدارة اليومية: one card with the shifts table and the close action.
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
    setState(() {
      _shifts = AppScope.of(context).shifts.history();
    });
  }

  Future<void> _close() async {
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
        const SnackBar(content: Text('اتقفلت الوردية')),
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
      padding: const EdgeInsets.fromLTRB(28, 24, 28, 28),
      child: FutureBuilder<List<Shift>>(
        future: _shifts,
        builder: (
          BuildContext context,
          AsyncSnapshot<List<Shift>> snapshot,
        ) {
          final List<Shift> shifts = snapshot.data ?? const <Shift>[];
          final bool anyOpen =
              shifts.any((Shift shift) => shift.isOpen);

          return SurfaceCard(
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
                            'إدارة اليومية',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          SizedBox(height: 3),
                          Text(
                            'إضافة حركة البيع وإغلاق الورديات',
                            style: TextStyle(
                              fontSize: 11,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    FilledButton(
                      onPressed: anyOpen && !_closing ? _close : null,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.danger.withOpacity(0.10),
                        foregroundColor: AppColors.danger,
                        disabledBackgroundColor: AppColors.canvas,
                        disabledForegroundColor: AppColors.textMuted,
                        minimumSize: const Size(0, 42),
                      ),
                      child: const Text('إغلاق الوردية'),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                if (snapshot.connectionState == ConnectionState.waiting)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: LinearProgressIndicator(minHeight: 2),
                  )
                else if (shifts.isEmpty)
                  const EmptyState(
                    icon: Icons.schedule_outlined,
                    title: 'مفيش ورديات مسجلة',
                  )
                else
                  AppTable(
                    headers: const <String>[
                      'الوردية',
                      'الموظف',
                      'وقت البدء',
                      'عهدة البداية',
                      'رصيد المتوقع',
                    ],
                    flexes: const <int>[3, 3, 2, 2, 2],
                    rows: <List<Widget>>[
                      for (final Shift shift in shifts)
                        <Widget>[
                          Text(
                            shift.title,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(shift.openedByName),
                          Text(Clock.time(shift.openedAt)),
                          Text(Num2.withCurrency(shift.openingCash)),
                          Text(
                            Num2.withCurrency(shift.expectedBalance),
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                    ],
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
