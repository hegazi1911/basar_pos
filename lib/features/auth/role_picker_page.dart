import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../app/format.dart';
import '../../app/widgets.dart';
import '../../data/models/models.dart';

/// Mock sign-in: pick one of the seeded staff accounts.
///
/// This is the one screen that changes completely when Supabase is wired in;
/// it becomes an email and password form calling Supabase auth.
class RolePickerPage extends StatefulWidget {
  const RolePickerPage({super.key});

  @override
  State<RolePickerPage> createState() => _RolePickerPageState();
}

class _RolePickerPageState extends State<RolePickerPage> {
  Future<List<Staff>>? _accounts;
  bool _busy = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _accounts ??= AppScope.of(context).auth.accounts();
  }

  Future<void> _signIn(Staff staff) async {
    if (_busy) {
      return;
    }
    setState(() => _busy = true);
    final AppServices services = AppScope.of(context);
    try {
      final Staff signedIn = await services.auth.signIn(staff.id);
      services.session.setStaff(signedIn);
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 32, 24, 16),
              child: Column(
                children: <Widget>[
                  Container(
                    height: 72,
                    width: 72,
                    decoration: BoxDecoration(
                      color: scheme.primary,
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: const Icon(
                      Icons.visibility_outlined,
                      color: Colors.white,
                      size: 36,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'بصار',
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'نقطة بيع النظارات',
                    style: TextStyle(color: scheme.outline),
                  ),
                ],
              ),
            ),
            Expanded(
              child: FutureBuilder<List<Staff>>(
                future: _accounts,
                builder: (
                  BuildContext context,
                  AsyncSnapshot<List<Staff>> snapshot,
                ) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final List<Staff> accounts =
                      snapshot.data ?? const <Staff>[];
                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    itemCount: accounts.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (BuildContext context, int index) {
                      final Staff staff = accounts[index];
                      return SurfaceCard(
                        onTap: _busy ? null : () => _signIn(staff),
                        child: Row(
                          children: <Widget>[
                            CircleAvatar(
                              radius: 22,
                              backgroundColor:
                                  scheme.primary.withOpacity(0.12),
                              child: Text(
                                staff.name.isEmpty ? '؟' : staff.name.substring(0, 1),
                                style: TextStyle(
                                  color: scheme.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    staff.name,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 15,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${staff.branchName} · ${staff.shift}',
                                    style: TextStyle(
                                      color: scheme.outline,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            StatusPill(
                              label: Fmt.role(staff.role),
                              color: staff.isSupervisor
                                  ? scheme.primary
                                  : scheme.outline,
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
              child: Text(
                'نسخة تجريبية: بيانات وهمية، من غير Supabase',
                style: TextStyle(color: scheme.outline, fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
