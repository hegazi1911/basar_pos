import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app_config.dart';
import 'pages/home_page.dart';
import 'pages/sign_in_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (AppConfig.isConfigured) {
    await Supabase.initialize(
      url: AppConfig.supabaseUrl,
      anonKey: AppConfig.supabaseAnonKey,
    );
  }

  runApp(const BasarPosApp());
}

class BasarPosApp extends StatelessWidget {
  const BasarPosApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Basar POS',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0F766E)),
      ),
      home: const _AuthGate(),
    );
  }
}

/// Shows the sign-in screen until there is a session, then the app shell.
class _AuthGate extends StatelessWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context) {
    if (!AppConfig.isConfigured) {
      return const _MissingConfigPage();
    }

    return StreamBuilder<AuthState>(
      stream: Supabase.instance.client.auth.onAuthStateChange,
      builder: (BuildContext context, AsyncSnapshot<AuthState> snapshot) {
        final Session? session = Supabase.instance.client.auth.currentSession;
        if (session == null) {
          return const SignInPage();
        }
        return HomePage(key: ValueKey<String>(session.user.id));
      },
    );
  }
}

/// Shown when the app was started without --dart-define values.
class _MissingConfigPage extends StatelessWidget {
  const _MissingConfigPage();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Basar POS')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Text(
              'Supabase is not configured',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            const Text('Start the app with your project URL and anon key:'),
            const SizedBox(height: 12),
            const Text(
              'flutter run \\\n'
              '  --dart-define=SUPABASE_URL=https://YOUR-PROJECT.supabase.co \\\n'
              '  --dart-define=SUPABASE_ANON_KEY=YOUR-ANON-KEY',
              style: TextStyle(fontFamily: 'monospace', fontSize: 13),
            ),
            const SizedBox(height: 12),
            const Text('See README.md for the full setup steps.'),
          ],
        ),
      ),
    );
  }
}
