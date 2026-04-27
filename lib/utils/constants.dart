/// App-wide constants
class AppConstants {
  // Map Configuration
  static const double defaultLatitude = 28.6139; // Default: Delhi, India
  static const double defaultLongitude = 77.2090;
  static const double defaultZoom = 13.0;
  static const double minZoom = 10.0;
  static const double maxZoom = 18.0;

  // Infrastructure Scoring Weights
  static const double roadWeight = 0.25;
  static const double waterWeight = 0.20;
  static const double electricityWeight = 0.20;
  static const double internetWeight = 0.15;
  static const double schoolWeight = 0.10;
  static const double hospitalWeight = 0.10;

  // Distance Thresholds (in meters)
  static const int excellentDistance = 1000;
  static const int goodDistance = 2000;
  static const int fairDistance = 3000;
  static const int poorDistance = 5000;

  // Status Colors
  static const int colorAvailable = 0xFF4CAF50; // Green
  static const int colorInvestment = 0xFF2196F3; // Blue
  static const int colorUnderConstruction = 0xFFFFC107; // Yellow/Amber
  static const int colorSold = 0xFFF44336; // Red

  // Infrastructure Score Colors
  static const int colorExcellent = 0xFF4CAF50; // Green
  static const int colorGood = 0xFF8BC34A; // Light Green
  static const int colorFair = 0xFFFFC107; // Amber
  static const int colorPoor = 0xFFFF9800; // Orange
  static const int colorVeryPoor = 0xFFF44336; // Red

  // Score Thresholds
  static const int scoreExcellent = 80;
  static const int scoreGood = 60;
  static const int scoreFair = 40;
  static const int scorePoor = 20;
}


