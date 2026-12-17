/// Connection settings and the switch between live and offline data.
///
/// The anon key is public by design: row level security in the database is what
/// protects the data. Nothing else is committed here.
///
///   flutter run -d chrome                       # mock repositories (offline)
///   flutter run -d chrome --dart-define=BASAR_LIVE=true
///   flutter build web --dart-define=BASAR_LIVE=true
class SupabaseConfig {
  const SupabaseConfig._();

  static const String url = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://zxnjtupggcilavoixptn.supabase.co',
  );

  static const String anonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Inp4bmp0dXBnZ2NpbGF2b2l4cHRuIiwicm9sZSI6ImFub24iLCJpYXQiOjE3OTc1MTAzMzEsImV4cCI6MjExMzA4NjMzMX0.RfDTe0WA9U_X-0sMI2TgxZmDsSDDpcIkotns3NPJxKk',
  );

  /// false keeps the in-memory repositories, so the app and the tests run with
  /// no network and no account.
  static const bool live = bool.fromEnvironment(
    'BASAR_LIVE',
    defaultValue: false,
  );

  /// Sign-in: the PIN is the identity. The auth email is `<pin>@basar.local`
  /// and the password is `<pin>basar`, because Supabase requires at least six
  /// characters. The PIN itself is four digits, so treat it as a kiosk code,
  /// not a real password; `pinSuffix` only satisfies the length rule.
  static const String loginDomain = 'basar.local';
  static const String pinSuffix = 'basar';

  static String emailForPin(String pin) => '$pin@$loginDomain';

  static String passwordForPin(String pin) => '$pin$pinSuffix';
}
