import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'app/app_scope.dart';
import 'app/theme.dart';
import 'data/mock/mock_repositories.dart';
import 'features/auth/role_picker_page.dart';
import 'features/home/home_shell.dart';

void main() {
  runApp(
    BasarApp(
      services: AppServices(
        auth: MockAuthRepository(),
        catalog: MockCatalogRepository(),
        orders: MockOrdersRepository(),
      ),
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

/// Shows the mock sign-in until someone is signed in, then the app shell.
class _Root extends StatelessWidget {
  const _Root();

  @override
  Widget build(BuildContext context) {
    final AppServices services = AppScope.of(context);
    return AnimatedBuilder(
      animation: services.session,
      builder: (BuildContext context, Widget? child) {
        if (!services.session.isSignedIn) {
          return const RolePickerPage();
        }
        return const HomeShell();
      },
    );
  }
}
