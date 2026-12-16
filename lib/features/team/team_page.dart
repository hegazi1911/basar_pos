import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../app/format.dart';
import '../../app/theme.dart';
import '../../app/widgets.dart';
import '../../data/models/models.dart';

class TeamPage extends StatefulWidget {
  const TeamPage({super.key});

  @override
  State<TeamPage> createState() => _TeamPageState();
}

class _TeamPageState extends State<TeamPage> {
  Future<List<Staff>>? _staff;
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
      _staff = AppScope.of(context).staff.list();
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
                      'فريق العمل',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'الموظفين والورديات والرواتب',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              FilledButton.icon(
                onPressed: _addStaff,
                icon: const Icon(Icons.person_add_alt, size: 18),
                label: const Text('إضافة موظف'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          FutureBuilder<List<Staff>>(
            future: _staff,
            builder: (
              BuildContext context,
              AsyncSnapshot<List<Staff>> snapshot,
            ) {
              final List<Staff> staff = snapshot.data ?? const <Staff>[];
              return SurfaceCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    SectionTitle(
                      'الموظفين',
                      subtitle: '${staff.length} موظف',
                    ),
                    if (snapshot.connectionState == ConnectionState.waiting)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 20),
                        child: LinearProgressIndicator(),
                      )
                    else
                      AppTable(
                        headers: const <String>[
                          'الموظف',
                          'الدور',
                          'الراتب',
                          'الوردية',
                          'الحالة',
                        ],
                        flexes: const <int>[4, 2, 2, 2, 2],
                        rows: <List<Widget>>[
                          for (final Staff member in staff)
                            <Widget>[
                              Text(
                                member.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              StatusPill(
                                label: Fmt.role(member.role),
                                color: member.isSupervisor
                                    ? AppColors.primary
                                    : AppColors.textMuted,
                              ),
                              Text(Fmt.money(member.salary)),
                              Text(member.shift),
                              StatusPill(
                                label: member.isActive ? 'نشط' : 'موقوف',
                                color: member.isActive
                                    ? AppColors.success
                                    : AppColors.danger,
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
  final TextEditingController _shift = TextEditingController(text: '11 ص - 7 م');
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
