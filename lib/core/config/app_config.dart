class AppConfig {
  final String baseUrl;
  final String apiKey;

  const AppConfig({required this.baseUrl, required this.apiKey});

  factory AppConfig.fromEnv() {
    const base = String.fromEnvironment('API_BASE_URL', defaultValue: '');
    const key = String.fromEnvironment('RESUME_API_KEY', defaultValue: '');
    if (base.trim().isEmpty) {
      throw Exception('API_BASE_URL is empty. Pass --dart-define=API_BASE_URL=...');
    }
    return AppConfig(baseUrl: base.trim(), apiKey: key.trim());
  }
}
// lib/core/config/app_config.dart

