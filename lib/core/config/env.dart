/// Secrets are NOT written in code. They are passed at build/run time:
///
///   flutter run --dart-define-from-file=env.json
///
/// where env.json (git-ignored, see env.example.json) contains:
///   { "SUPABASE_URL": "https://xxxx.supabase.co", "SUPABASE_PUBLISHABLE_KEY": "sb_publishable_..." }
///
/// Without it the app runs in demo mode (local guest + sample songs).
class Env {
  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');

  /// Dashboard → Project Settings → API Keys → publishable (or legacy anon) key.
  static const supabaseKey = String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');

  static bool get hasSupabase =>
      supabaseUrl.isNotEmpty && supabaseKey.isNotEmpty;
}
