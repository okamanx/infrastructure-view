import 'package:flutter/foundation.dart';
import '../models/land_model.dart';
import '../services/land_service.dart';

class LandProvider with ChangeNotifier {
  final LandService _landService = LandService();
  
  List<LandModel> _lands = [];
  LandModel? _selectedLand;
  bool _isLoading = false;
  String? _error;

  List<LandModel> get lands => _lands;
  LandModel? get selectedLand => _selectedLand;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Fetch lands within bounds
  Future<void> fetchLandsInBounds({
    required double minLat,
    required double maxLat,
    required double minLng,
    required double maxLng,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _lands = await _landService.fetchLandsInBounds(
        minLat: minLat,
        maxLat: maxLat,
        minLng: minLng,
        maxLng: maxLng,
      );
      
      // Infrastructure scores are already calculated by database trigger
      
      _error = null;
    } catch (e) {
      _error = 'Failed to fetch lands: $e';
      _lands = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Select a land parcel
  void selectLand(LandModel land) {
    _selectedLand = land;
    notifyListeners();
  }

  /// Clear selection
  void clearSelection() {
    _selectedLand = null;
    notifyListeners();
  }

  /// Get lands by status
  List<LandModel> getLandsByStatus(LandStatus status) {
    return _lands.where((land) => land.status == status).toList();
  }

  /// Get color for land status
  static int getStatusColor(LandStatus status) {
    switch (status) {
      case LandStatus.available:
        return 0xFF4CAF50; // Green
      case LandStatus.investment:
        return 0xFF2196F3; // Blue
      case LandStatus.underConstruction:
        return 0xFFFFC107; // Yellow/Amber
      case LandStatus.sold:
        return 0xFFF44336; // Red
    }
  }
}

