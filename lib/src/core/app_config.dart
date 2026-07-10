class AppConfig {
  final String apiBaseUrl;
  final String? apiKey;
  final String? refreshToken;

  const AppConfig({
    required this.apiBaseUrl,
    this.apiKey,
    this.refreshToken,
  });

  static AppConfig fromEnvironment() {
    return AppConfig(
      apiBaseUrl: const String.fromEnvironment(
        'API_BASE_URL',
        defaultValue: 'http://api.formwork.internal',
      ),
      apiKey: const bool.hasEnvironment('API_KEY')
          ? const String.fromEnvironment('API_KEY')
          : null,
      refreshToken: const bool.hasEnvironment('REFRESH_TOKEN')
          ? const String.fromEnvironment('REFRESH_TOKEN')
          : null,
    );
  }
}
