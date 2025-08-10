class AppConstants {
  // App Information
  static const String appName = 'Polaris Clone';
  static const String appVersion = '1.0.0';

  // API Configuration
  static const String baseUrl =
      'https://api.polaris.com'; // Change when you have BE
  static const int apiTimeout = 30000; // 30 seconds

  // Colors
  static const int primaryColorHex = 0xFF0F172A;
  static const int secondaryColorHex = 0xFF1E3A8A;
  static const int accentColorHex = 0xFF1E40AF; // Darker blue

  // Dimensions
  static const double cardHeight = 150.0; // Same as image height - no grey area
  static const double cardWidth = 150.0; // Same as image width
  static const double imageHeight = 150.0; // 150x150 image
  static const double borderRadius = 12.0;

  // Animation Durations
  static const Duration shortAnimation = Duration(milliseconds: 200);
  static const Duration mediumAnimation = Duration(milliseconds: 300);
  static const Duration longAnimation = Duration(milliseconds: 500);

  // Storage Keys
  static const String userPreferencesKey = 'user_preferences';
  static const String authTokenKey = 'auth_token';
  static const String favoriteProjectsKey = 'favorite_projects';
}
