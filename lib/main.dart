import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app/app_scope.dart';
import 'app/supabase_config.dart';
import 'app/theme.dart';
import 'data/mock/mock_extra_repositories.dart';
import 'data/mock/mock_repositories.dart';
import 'data/supabase/supabase_auth_repository.dart';
import 'data/supabase/supabase_repositories.dart';
import 'features/auth/sign_in_page.dart';
import 'features/shell/app_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (SupabaseConfig.live) {
    await Supabase.initialize(
      url: SupabaseConfig.url,
      anonKey: SupabaseConfig.anonKey,
    );
    runApp(BasarApp(services: _liveServices(Supabase.instance.client)));
    return;
  }
  runApp(BasarApp(services: _mockServices()));
}

/// Live data: every screen reads the same interfaces, backed by Supabase.
AppServices _liveServices(SupabaseClient db) {
  final SupabaseOrdersRepository orders = SupabaseOrdersRepository(db);
  final SupabaseExpensesRepository expenses = SupabaseExpensesRepository(db);
  final SupabaseStaffRepository staff = SupabaseStaffRepository(db);
  return AppServices(
    auth: SupabaseAuthRepository(db),
    catalog: SupabaseCatalogRepository(db),
    orders: orders,
    expenses: expenses,
    staff: staff,
    shifts: SupabaseShiftRepository(db, orders),
    stock: SupabaseStockRepository(db),
    prices: SupabasePriceRepository(db),
    reports: SupabaseReportsRepository(db, orders, expenses, staff),
  );
}

/// Offline development and the widget tests: the same data, in memory.
AppServices _mockServices() {
  final MockOrdersRepository orders = MockOrdersRepository();
  final MockExpensesRepository expenses = MockExpensesRepository();
  final MockStaffRepository staff = MockStaffRepository();
  return AppServices(
    auth: MockAuthRepository(),
    catalog: MockCatalogRepository(),
    orders: orders,
    expenses: expenses,
    staff: staff,
    shifts: MockShiftRepository(orders: orders),
    stock: MockStockRepository(),
    prices: MockPriceRepository(),
    reports: MockReportsRepository(
      orders: orders,
      expenses: expenses,
      staff: staff,
    ),
  );
}

class BasarApp extends StatelessWidget {
  const BasarApp({super.key, required this.services});

  final AppServices services;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      services: services,
      child: MaterialApp(
        title: 'بصار POS',
        debugShowCheckedModeBanner: false,
        locale: const Locale('ar', 'EG'),
        supportedLocales: const <Locale>[
          Locale('ar', 'EG'),
          Locale('ar'),
          Locale('en'),
        ],
        localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        theme: AppTheme.light(),
        home: const _Root(),
      ),
    );
  }
}

class _Root extends StatelessWidget {
  const _Root();

  @override
  Widget build(BuildContext context) {
    final AppServices services = AppScope.of(context);
    return AnimatedBuilder(
      animation: services.session,
      builder: (BuildContext context, Widget? child) {
        if (!services.session.isSignedIn) {
          return const SignInPage();
        }
        return const AppShell();
      },
    );
  }
}
