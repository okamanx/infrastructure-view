import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';
import '../models/land_model.dart';

class MapProvider with ChangeNotifier {
  double _latitude = 28.6139; // Default: Delhi, India
  double _longitude = 77.2090;
  double _zoom = 13.0;
  bool _is3DMode = false;
  LandModel? _tappedLand;
  LatLng? _highlightedArea;

  double get latitude => _latitude;
  double get longitude => _longitude;
  double get zoom => _zoom;
  bool get is3DMode => _is3DMode;
  LandModel? get tappedLand => _tappedLand;
  LatLng? get highlightedArea => _highlightedArea;

  /// Update map position
  void updatePosition(double lat, double lng) {
    _latitude = lat;
    _longitude = lng;
    notifyListeners();
  }

  /// Update zoom level
  void updateZoom(double newZoom) {
    _zoom = newZoom;
    notifyListeners();
  }

  /// Toggle 3D mode
  void toggle3DMode() {
    _is3DMode = !_is3DMode;
    notifyListeners();
  }

  /// Set tapped land
  void setTappedLand(LandModel? land) {
    _tappedLand = land;
    notifyListeners();
  }

  /// Clear tapped land
  void clearTappedLand() {
    _tappedLand = null;
    notifyListeners();
  }

  /// Set highlighted area
  void setHighlightedArea(LatLng? location) {
    _highlightedArea = location;
    notifyListeners();
  }

  /// Clear highlighted area
  void clearHighlightedArea() {
    _highlightedArea = null;
    notifyListeners();
  }

  /// Get bounds for current view
  Map<String, double> getBounds() {
    // Approximate bounds based on zoom level
    final latDelta = 180 / (1 << _zoom.toInt()) * 0.5;
    final lngDelta = 360 / (1 << _zoom.toInt()) * 0.5;

    return {
      'minLat': _latitude - latDelta,
      'maxLat': _latitude + latDelta,
      'minLng': _longitude - lngDelta,
      'maxLng': _longitude + lngDelta,
    };
  }
}

