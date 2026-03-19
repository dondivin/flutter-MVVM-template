enum Environment { dev, staging, prod }

class EnvironmentService {
  static Environment _current = Environment.dev;

  static Environment get current => _current;
  static bool get isDev => _current == Environment.dev;
  static bool get isStaging => _current == Environment.staging;
  static bool get isProd => _current == Environment.prod;

  static void initialize(Environment env) {
    _current = env;
  }

  static EnvironmentConfig get config {
    switch (_current) {
      case Environment.dev:
        return EnvironmentConfig.dev();
      case Environment.staging:
        return EnvironmentConfig.staging();
      case Environment.prod:
        return EnvironmentConfig.prod();
    }
  }
}

class EnvironmentConfig {
  final String appName;
  final String baseApiUrl;
  final String cloudinaryCloudName;
  final String cloudinaryUploadPreset;
  final bool enableLogging;

  /// TMDB API key for movies/series (get free key at themoviedb.org). Empty = mock data.
  final String tmdbApiKey;

  /// API-Football key (api-football.com via RapidAPI, free: 100 req/day). Empty = mock data.
  final String apiFootballKey;

  const EnvironmentConfig({
    required this.appName,
    required this.baseApiUrl,
    required this.cloudinaryCloudName,
    required this.cloudinaryUploadPreset,
    required this.enableLogging,
    this.tmdbApiKey = '',
    this.apiFootballKey = '',
  });

  factory EnvironmentConfig.dev() => const EnvironmentConfig(
        appName: 'App (Dev)',
        baseApiUrl: 'https://dev-api.example.com',
        cloudinaryCloudName: 'your_cloud_name',
        cloudinaryUploadPreset: 'your_preset',
        enableLogging: true,
        tmdbApiKey: '',
        apiFootballKey: '',
      );

  factory EnvironmentConfig.staging() => const EnvironmentConfig(
        appName: 'App (Staging)',
        baseApiUrl: 'https://staging-api.example.com',
        cloudinaryCloudName: 'your_cloud_name',
        cloudinaryUploadPreset: 'your_preset',
        enableLogging: true,
        tmdbApiKey: '',
        apiFootballKey: '',
      );

  factory EnvironmentConfig.prod() => const EnvironmentConfig(
        appName: 'App',
        baseApiUrl: 'https://api.example.com',
        cloudinaryCloudName: 'your_cloud_name',
        cloudinaryUploadPreset: 'your_preset',
        enableLogging: false,
        tmdbApiKey: '',
        apiFootballKey: '',
      );
}
