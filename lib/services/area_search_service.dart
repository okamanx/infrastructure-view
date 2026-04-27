import 'package:geocoding/geocoding.dart';
import 'package:latlong2/latlong.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class AreaInfo {
  final String name;
  final LatLng location;
  final String? address;
  final String? city;
  final String? state;
  final String? country;
  final Map<String, dynamic>? additionalInfo;

  AreaInfo({
    required this.name,
    required this.location,
    this.address,
    this.city,
    this.state,
    this.country,
    this.additionalInfo,
  });
}

class AreaSearchService {
  /// Search for an area by name and get location
  Future<AreaInfo?> searchArea(String query) async {
    try {
      // Try geocoding first
      final locations = await locationFromAddress(query);
      
      if (locations.isNotEmpty) {
        final location = locations.first;
        final placemarks = await placemarkFromCoordinates(
          location.latitude,
          location.longitude,
        );

        final placemark = placemarks.isNotEmpty ? placemarks.first : null;

        return AreaInfo(
          name: query,
          location: LatLng(location.latitude, location.longitude),
          address: placemark?.street,
          city: placemark?.locality ?? placemark?.subAdministrativeArea,
          state: placemark?.administrativeArea,
          country: placemark?.country,
        );
      }

      // Fallback: Try OpenStreetMap Nominatim API
      return await _searchWithNominatim(query);
    } catch (e) {
      print('Error searching area: $e');
      // Try Nominatim as fallback
      return await _searchWithNominatim(query);
    }
  }

  /// Search using OpenStreetMap Nominatim API
  Future<AreaInfo?> _searchWithNominatim(String query) async {
    try {
      final encodedQuery = Uri.encodeComponent(query);
      final url = Uri.parse(
        'https://nominatim.openstreetmap.org/search?q=$encodedQuery&format=json&limit=1',
      );

      final response = await http.get(
        url,
        headers: {
          'User-Agent': 'InfrastructureViewApp/1.0',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as List;
        if (data.isNotEmpty) {
          final result = data.first as Map<String, dynamic>;
          return AreaInfo(
            name: result['display_name'] as String? ?? query,
            location: LatLng(
              double.parse(result['lat'] as String),
              double.parse(result['lon'] as String),
            ),
            address: result['display_name'] as String?,
            city: result['address']?['city'] as String? ??
                result['address']?['town'] as String?,
            state: result['address']?['state'] as String?,
            country: result['address']?['country'] as String?,
            additionalInfo: result['address'] as Map<String, dynamic>?,
          );
        }
      }
    } catch (e) {
      print('Error with Nominatim: $e');
    }
    return null;
  }

  /// Get detailed area information
  Future<Map<String, dynamic>> getAreaDetails(LatLng location) async {
    try {
      // Use reverse geocoding
      final placemarks = await placemarkFromCoordinates(
        location.latitude,
        location.longitude,
      );

      if (placemarks.isNotEmpty) {
        final placemark = placemarks.first;
        return {
          'address': _formatAddress(placemark),
          'city': placemark.locality ?? placemark.subAdministrativeArea,
          'state': placemark.administrativeArea,
          'country': placemark.country,
          'postal_code': placemark.postalCode,
          'coordinates': {
            'latitude': location.latitude,
            'longitude': location.longitude,
          },
        };
      }
    } catch (e) {
      print('Error getting area details: $e');
    }

    return {
      'coordinates': {
        'latitude': location.latitude,
        'longitude': location.longitude,
      },
    };
  }

  String _formatAddress(Placemark placemark) {
    final parts = <String>[];
    if (placemark.street != null) parts.add(placemark.street!);
    if (placemark.subLocality != null) parts.add(placemark.subLocality!);
    if (placemark.locality != null) parts.add(placemark.locality!);
    if (placemark.administrativeArea != null) {
      parts.add(placemark.administrativeArea!);
    }
    if (placemark.country != null) parts.add(placemark.country!);
    return parts.join(', ');
  }

  /// Get nearby amenities and statistics
  Future<Map<String, dynamic>> getAreaStatistics(LatLng location) async {
    // This can be enhanced with additional APIs
    // For now, return basic structure
    return {
      'population_density': 'Medium',
      'development_status': 'Urban',
      'nearby_amenities': [],
    };
  }
}

