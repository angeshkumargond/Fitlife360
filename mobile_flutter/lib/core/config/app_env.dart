/// Runtime environment configuration injected via `--dart-define`.
/// Never hardcode secret keys in client source code.
class AppEnv {
  static const String supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const String supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');
  static const String mediaCdnUrl = String.fromEnvironment('MEDIA_CDN_URL');

  static bool get isSupabaseConfigured =>
      supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;
}
