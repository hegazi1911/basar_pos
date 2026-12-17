import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../app/format.dart';
import '../../app/theme.dart';
import '../../app/widgets.dart';
import '../../data/models/models.dart';

/// فريق العمل: one card with the team table and the add action.
class TeamPage extends StatefulWidget {
  const TeamPage({super.key});

  @override
  State<TeamPage> createState() => _TeamPageState();
}

class _TeamPageState extends State<TeamPage> {
  Future<List<Staff>>? _staff;
  Future<List<Shift>>? _shifts;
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
    final AppServices services = AppScope.of(context);
    setState(() {
      _staff = services.staff.list();
      _shifts = services.shifts.history();
    });
  }

  Future<void> _addStaff() async {
    final _StaffInput? input = await showDialog<_StaffInput>(
      context: context,
      builder: (BuildContext context) => const _StaffDialog(),
    );
    if (input == null || !mounted) {
      return;
    }
    await AppScope.of(context).staff.add(
          name: input.name,
          role: input.role,
          salary: input.salary,
          shift: input.shift,
        );
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('اتضاف الموظف')),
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
                        'فريق العمل',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      SizedBox(height: 3),
                      Text(
                        'الموظفين والورديات والرواتب',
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
                  onPressed: _addStaff,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(0, 42),
                  ),
                  icon: const Icon(Icons.person_add_alt, size: 18),
                  label: const Text('إضافة موظف'),
                ),
              ],
            ),
            const SizedBox(height: 20),
            FutureBuilder<List<Staff>>(
              future: _staff,
              builder: (
                BuildContext context,
                AsyncSnapshot<List<Staff>> staffSnapshot,
              ) {
                return FutureBuilder<List<Shift>>(
                  future: _shifts,
                  builder: (
                    BuildContext context,
                    AsyncSnapshot<List<Shift>> shiftSnapshot,
                  ) {
                    final List<Staff> staff =
                        staffSnapshot.data ?? const <Staff>[];
                    final List<Shift> shifts =
                        shiftSnapshot.data ?? const <Shift>[];
                    final String? signedIn =
                        AppScope.of(context).session.staff?.name;
                    final Set<String> working = <String>{
                      for (final Shift shift in shifts)
                        if (shift.isOpen) shift.openedByName,
                      if (signedIn != null) signedIn,
                    };

                    final bool loading =
                        staffSnapshot.connectionState ==
                                ConnectionState.waiting ||
                            shiftSnapshot.connectionState ==
                                ConnectionState.waiting;
                    if (loading) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 24),
                        child: LinearProgressIndicator(minHeight: 2),
                      );
                    }
                    if (staff.isEmpty) {
                      return const EmptyState(
                        icon: Icons.groups_outlined,
                        title: 'مفيش موظفين مسجلين',
                      );
                    }

                    return AppTable(
                      headers: const <String>[
                        'الموظف',
                        'الدور',
                        'الراتب',
                        'الوردية',
                        'الحالة',
                      ],
                      flexes: const <int>[4, 3, 2, 2, 3],
                      rows: <List<Widget>>[
                        for (final Staff member in staff)
                          <Widget>[
                            Text(
                              member.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              member.jobTitle.isEmpty
                                  ? Fmt.role(member.role)
                                  : member.jobTitle,
                            ),
                            Text(Num2.withCurrency(member.salary)),
                            Text(member.shift),
                            StatusPill(
                              label: !member.isActive
                                  ? 'موقوف'
                                  : (working.contains(member.name)
                                      ? 'يعمل الآن'
                                      : 'نشط'),
                              color: !member.isActive
                                  ? AppColors.danger
                                  : (working.contains(member.name)
                                      ? AppColors.success
                                      : AppColors.primary),
                            ),
                          ],
                      ],
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _StaffInput {
  const _StaffInput({
    required this.name,
    required this.role,
    required this.salary,
    required this.shift,
  });

  final String name;
  final StaffRole role;
  final int salary;
  final String shift;
}

class _StaffDialog extends StatefulWidget {
  const _StaffDialog();

  @override
  State<_StaffDialog> createState() => _StaffDialogState();
}

class _StaffDialogState extends State<_StaffDialog> {
  final TextEditingController _name = TextEditingController();
  final TextEditingController _salary = TextEditingController();
  final TextEditingController _shift =
      TextEditingController(text: 'صباحية');
  StaffRole _role = StaffRole.employee;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _salary.dispose();
    _shift.dispose();
    super.dispose();
  }

  void _save() {
    if (_name.text.trim().isEmpty) {
      setState(() => _error = 'اكتب اسم الموظف');
      return;
    }
    Navigator.of(context).pop(
      _StaffInput(
        name: _name.text.trim(),
        role: _role,
        salary: Fmt.parseMoney(_salary.text),
        shift: _shift.text.trim(),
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
                      'إضافة موظف',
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
                decoration: const InputDecoration(labelText: 'الاسم'),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: <Widget>[
                  for (final StaffRole role in StaffRole.values)
                    ChoiceChip(
                      label: Text(Fmt.role(role)),
                      selected: _role == role,
                      onSelected: (_) => setState(() => _role = role),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _salary,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'الراتب الشهري',
                  suffixText: 'ج.م',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _shift,
                decoration: const InputDecoration(labelText: 'الوردية'),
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
