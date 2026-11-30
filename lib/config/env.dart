/// Values that come in at build time instead of living in the repo.
///
/// Copy env.example.json to env.json, fill it in, then:
///   flutter run --dart-define-from-file=env.json
///   flutter build web --dart-define-from-file=env.json
///
/// env.json is in .gitignore. Keep it that way.
abstract final class Env {
  static const geminiApiKey = String.fromEnvironment('GEMINI_API_KEY');
  static const geminiModel = String.fromEnvironment('GEMINI_MODEL', defaultValue: 'gemini-3.8-flash');

  static bool get hasGemini => geminiApiKey.isNotEmpty;
}
