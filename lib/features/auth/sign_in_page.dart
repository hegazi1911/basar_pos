import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../app/format.dart';
import '../../app/theme.dart';
import '../../data/models/models.dart';

/// The sign-in screen from the design: brand panel on the right, a card on the
/// left with a role choice and a PIN keypad.
///
/// The accounts are still the mock ones. A PIN is not checked yet: any four
/// digits sign you in as the first seeded account for the chosen role, and the
/// account list can be opened to pick a specific one.
class SignInPage extends StatefulWidget {
  const SignInPage({super.key});

  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> {
  Future<List<Staff>>? _accounts;
  bool _hasDemoAccounts = false;
  bool _started = false;
  bool _busy = false;
  StaffRole _role = StaffRole.employee;
  String _pin = '';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started) {
      _started = true;
      _accounts = AppScope.of(context).auth.accounts();
      _accounts!.then((List<Staff> list) {
        if (mounted && list.isNotEmpty) {
          setState(() => _hasDemoAccounts = true);
        }
      });
    }
  }

  void _press(String digit) {
    if (_busy || _pin.length >= 4) {
      return;
    }
    setState(() => _pin = '$_pin$digit');
    if (_pin.length == 4) {
      _submit();
    }
  }

  void _clear() => setState(() => _pin = '');

  void _backspace() {
    if (_pin.isEmpty) {
      return;
    }
    setState(() => _pin = _pin.substring(0, _pin.length - 1));
  }

  Future<void> _submit() async {
    if (_busy) {
      return;
    }
    setState(() => _busy = true);
    final AppServices services = AppScope.of(context);
    try {
      final Staff signedIn =
          await services.auth.signInWithPin(role: _role, pin: _pin);
      services.session.setStaff(signedIn);
    } catch (error) {
      if (mounted) {
        setState(() => _pin = '');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('مش قادر أسجل الدخول: $error')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _pickAccount() async {
    final AppServices services = AppScope.of(context);
    final List<Staff> accounts =
        await (_accounts ?? services.auth.accounts());
    if (!mounted) {
      return;
    }
    final Staff? picked = await showModalBottomSheet<Staff>(
      context: context,
      showDragHandle: true,
      builder: (BuildContext context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'الحسابات التجريبية',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
              ),
            ),
            for (final Staff staff in accounts)
              ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppColors.primarySoft,
                  child: Text(
                    staff.name.isEmpty ? '؟' : staff.name.substring(0, 1),
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                title: Text(staff.name),
                subtitle: Text('${Fmt.role(staff.role)} · ${staff.shift}'),
                onTap: () => Navigator.of(context).pop(staff),
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (picked == null || !mounted) {
      return;
    }
    setState(() => _role = picked.role);
    final Staff signedIn = await services.auth.signIn(picked.id);
    services.session.setStaff(signedIn);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final Widget card = _formCard();
          if (constraints.maxWidth < 980) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Center(child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: card,
              )),
            );
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const Expanded(flex: 6, child: _BrandPanel()),
              Expanded(
                flex: 5,
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(32),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 460),
                      child: card,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _formCard() {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x0A16211E),
            blurRadius: 18,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const Text(
            'مرحبا بعودتك',
            style: TextStyle(fontSize: 12, color: AppColors.textMuted),
          ),
          const SizedBox(height: 4),
          const Text(
            'تسجيل الدخول',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'اختر نوع الحساب وأدخل رمز PIN الخاص بك',
            style: TextStyle(fontSize: 12, color: AppColors.textMuted),
          ),
          const SizedBox(height: 20),
          Row(
            children: <Widget>[
              Expanded(
                child: _RoleCard(
                  label: 'موظف مبيعات',
                  subtitle: 'نقطة البيع وخدمة العملاء',
                  icon: Icons.shopping_cart_outlined,
                  selected: _role == StaffRole.employee,
                  onTap: () => setState(() => _role = StaffRole.employee),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _RoleCard(
                  label: 'مشرف الفرع',
                  subtitle: 'الإدارة والتقارير والمخزون',
                  icon: Icons.grid_view_outlined,
                  selected: _role == StaffRole.supervisor,
                  onTap: () => setState(() => _role = StaffRole.supervisor),
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          const Text(
            'رمز الدخول',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: <Widget>[
              for (int i = 0; i < 4; i++)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 10),
                  child: _PinBox(filled: i < _pin.length, active: i == _pin.length),
                ),
            ],
          ),
          const SizedBox(height: 20),
          _Keypad(
            onDigit: _press,
            onClear: _clear,
            onBackspace: _backspace,
          ),
          const SizedBox(height: 16),
          if (_hasDemoAccounts)
            Center(
              child: TextButton(
                onPressed: _busy ? null : _pickAccount,
                child: const Text('أدخل رمز الدخول التجريبي'),
              ),
            ),
          if (_busy)
            const Padding(
              padding: EdgeInsets.only(top: 4),
              child: LinearProgressIndicator(minHeight: 2),
            ),
        ],
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  const _RoleCard({
    required this.label,
    required this.subtitle,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String subtitle;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.primarySoft : Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.border,
              width: selected ? 1.6 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Icon(
                    icon,
                    size: 20,
                    color: selected ? AppColors.primary : AppColors.textMuted,
                  ),
                  const Spacer(),
                  if (selected)
                    const Icon(
                      Icons.check_circle,
                      size: 18,
                      color: AppColors.primary,
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: selected ? AppColors.primary : AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 10,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PinBox extends StatelessWidget {
  const _PinBox({required this.filled, required this.active});

  final bool filled;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 54,
      width: 54,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: filled ? AppColors.primarySoft : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: active ? AppColors.primary : AppColors.border,
          width: active ? 1.6 : 1,
        ),
      ),
      child: filled
          ? Container(
              height: 12,
              width: 12,
              decoration: const BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
              ),
            )
          : null,
    );
  }
}

class _Keypad extends StatelessWidget {
  const _Keypad({
    required this.onDigit,
    required this.onClear,
    required this.onBackspace,
  });

  final ValueChanged<String> onDigit;
  final VoidCallback onClear;
  final VoidCallback onBackspace;

  @override
  Widget build(BuildContext context) {
    final List<Widget> rows = <Widget>[
      for (final List<String> row in const <List<String>>[
        <String>['1', '2', '3'],
        <String>['4', '5', '6'],
        <String>['7', '8', '9'],
      ])
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            children: <Widget>[
              for (final String digit in row)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: _KeyButton(
                      label: digit,
                      onTap: () => onDigit(digit),
                    ),
                  ),
                ),
            ],
          ),
        ),
      Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: _KeyButton(label: 'مسح', onTap: onClear),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: _KeyButton(label: '0', onTap: () => onDigit('0')),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: _KeyButton(
                  label: 'حذف',
                  icon: Icons.backspace_outlined,
                  onTap: onBackspace,
                ),
              ),
            ),
          ],
        ),
      ),
    ];

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Column(children: rows),
    );
  }
}

class _KeyButton extends StatelessWidget {
  const _KeyButton({required this.label, required this.onTap, this.icon});

  final String label;
  final IconData? icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFF1F4F3),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          height: 48,
          child: Center(
            child: icon != null
                ? Icon(icon, size: 18, color: AppColors.textPrimary)
                : Text(
                    label,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

class _BrandPanel extends StatelessWidget {
  const _BrandPanel();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.primary,
      padding: const EdgeInsets.fromLTRB(48, 40, 48, 36),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                height: 42,
                width: 42,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.16),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.visibility_outlined,
                  color: Colors.white,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'بصار',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    'نظام إدارة متاجر النظارات',
                    style: TextStyle(color: Colors.white70, fontSize: 11),
                  ),
                ],
              ),
            ],
          ),
          const Spacer(),
          const Text(
            'إدارة أذكى، خدمة أفضل.',
            style: TextStyle(
              color: AppColors.accent,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'كل ما يحتاجه متجرك\nفي نظام واحد',
            style: TextStyle(
              color: Colors.white,
              fontSize: 34,
              height: 1.25,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 16),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: const Text(
              'نقاط بيع سريعة، مخزون مضبوط، وتقارير مالية وتحليلات '
              'في مكان واحد يساعدك تدير فرعك بثقة.',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 13,
                height: 1.7,
              ),
            ),
          ),
          const Spacer(),
          const Row(
            children: <Widget>[
              _Feature(icon: Icons.point_of_sale_outlined, label: 'نقطة بيع'),
              SizedBox(width: 24),
              _Feature(icon: Icons.inventory_2_outlined, label: 'مخزون'),
              SizedBox(width: 24),
              _Feature(icon: Icons.insights_outlined, label: 'تقارير'),
            ],
          ),
        ],
      ),
    );
  }
}

class _Feature extends StatelessWidget {
  const _Feature({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          height: 30,
          width: 30,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.12),
            borderRadius: BorderRadius.circular(9),
          ),
          child: Icon(icon, size: 16, color: Colors.white),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 12),
        ),
      ],
    );
  }
}
