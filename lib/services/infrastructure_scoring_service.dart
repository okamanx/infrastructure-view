import '../models/land_model.dart';

/// Infrastructure Scoring Service
/// 
/// Calculates infrastructure scores based on various factors
class InfrastructureScoringService {
  // Weighted scoring formula as per requirements
  static const double roadWeight = 0.25;
  static const double waterWeight = 0.20;
  static const double electricityWeight = 0.20;
  static const double internetWeight = 0.15;
  static const double schoolWeight = 0.10;
  static const double hospitalWeight = 0.10;

  /// Calculate infrastructure score for a land parcel
  /// 
  /// Formula:
  /// Score = (road * 0.25) + (water * 0.20) + (electricity * 0.20) + 
  ///         (internet * 0.15) + (school_score * 0.10) + (hospital_score * 0.10)
  static int calculateInfrastructureScore(LandModel land) {
    final roadScore = land.roadAccessScore * roadWeight;
    final waterScore = land.waterScore * waterWeight;
    final electricityScore = land.electricityScore * electricityWeight;
    final internetScore = land.internetScore * internetWeight;
    
    // Calculate school score based on distance
    final schoolScore = _calculateDistanceScore(
      land.schoolDistanceMeters,
      maxDistance: 5000,
    ) * schoolWeight;
    
    // Calculate hospital score based on distance
    final hospitalScore = _calculateDistanceScore(
      land.hospitalDistanceMeters,
      maxDistance: 5000,
    ) * hospitalWeight;

    final totalScore = roadScore +
        waterScore +
        electricityScore +
        internetScore +
        schoolScore +
        hospitalScore;

    return totalScore.round().clamp(0, 100);
  }

  /// Calculate score based on distance (closer = higher score)
  static int _calculateDistanceScore(int? distanceMeters, {int maxDistance = 5000}) {
    if (distanceMeters == null) return 0;
    
    if (distanceMeters <= 1000) return 100;
    if (distanceMeters <= 2000) return 75;
    if (distanceMeters <= 3000) return 50;
    if (distanceMeters <= maxDistance) return 25;
    return 0;
  }

  /// Get infrastructure score breakdown
  static Map<String, double> getScoreBreakdown(LandModel land) {
    return {
      'road': land.roadAccessScore * roadWeight,
      'water': land.waterScore * waterWeight,
      'electricity': land.electricityScore * electricityWeight,
      'internet': land.internetScore * internetWeight,
      'school': _calculateDistanceScore(land.schoolDistanceMeters) * schoolWeight,
      'hospital': _calculateDistanceScore(land.hospitalDistanceMeters) * hospitalWeight,
    };
  }

  /// Get infrastructure rating label
  static String getInfrastructureRating(int score) {
    if (score >= 80) return 'Excellent';
    if (score >= 60) return 'Good';
    if (score >= 40) return 'Fair';
    if (score >= 20) return 'Poor';
    return 'Very Poor';
  }

  /// Get infrastructure rating color
  static int getInfrastructureColor(int score) {
    if (score >= 80) return 0xFF4CAF50; // Green
    if (score >= 60) return 0xFF8BC34A; // Light Green
    if (score >= 40) return 0xFFFFC107; // Amber
    if (score >= 20) return 0xFFFF9800; // Orange
    return 0xFFF44336; // Red
  }
}


