import 'package:flutter/foundation.dart';
import '../models/property_listing_model.dart';
import '../services/property_scraper_service.dart';

class PropertyProvider with ChangeNotifier {
  final PropertyScraperService _scraperService = PropertyScraperService();

  List<PropertyListingModel> _properties = [];
  bool _isScraping = false;
  String? _error;
  DateTime? _lastScrapedAt;

  List<PropertyListingModel> get properties => _properties;
  bool get isScraping => _isScraping;
  String? get error => _error;
  DateTime? get lastScrapedAt => _lastScrapedAt;

  /// Scrape properties near a location
  Future<void> scrapePropertiesNearLocation({
    required double latitude,
    required double longitude,
    double radiusKm = 5.0,
    String? city,
  }) async {
    _isScraping = true;
    _error = null;
    notifyListeners();

    try {
      _properties = await _scraperService.scrapePropertiesNearLocation(
        latitude: latitude,
        longitude: longitude,
        radiusKm: radiusKm,
        city: city,
      );

      _lastScrapedAt = DateTime.now();
      _error = null;
    } catch (e) {
      _error = 'Failed to scrape properties: $e';
      _properties = [];
    } finally {
      _isScraping = false;
      notifyListeners();
    }
  }

  /// Get properties by price range
  List<PropertyListingModel> getPropertiesByPriceRange({
    double? minPrice,
    double? maxPrice,
  }) {
    return _properties.where((property) {
      if (property.price == null) return false;
      if (minPrice != null && property.price! < minPrice) return false;
      if (maxPrice != null && property.price! > maxPrice) return false;
      return true;
    }).toList();
  }

  /// Get properties by type
  List<PropertyListingModel> getPropertiesByType(String propertyType) {
    return _properties
        .where((property) => property.propertyType == propertyType)
        .toList();
  }

  /// Clear properties
  void clearProperties() {
    _properties = [];
    notifyListeners();
  }
}


