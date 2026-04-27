import 'dart:math';
import 'package:latlong2/latlong.dart';
import '../models/property_listing_model.dart';

/// Demo Property Service
/// Generates realistic demo property data when scraping fails
class DemoPropertyService {
  final Random _random = Random();
  final List<String> _propertyTypes = ['flat', 'apartment', 'house', 'villa', 'penthouse'];
  final List<String> _areas = [
    'Connaught Place', 'Gurgaon', 'Noida', 'Dwarka', 'Rohini',
    'Andheri', 'Bandra', 'Powai', 'Thane', 'Navi Mumbai',
    'Koramangala', 'Indiranagar', 'Whitefield', 'Marathahalli', 'HSR Layout',
  ];

  /// Generate demo properties near a location
  List<PropertyListingModel> generateDemoProperties({
    required double latitude,
    required double longitude,
    int count = 15,
  }) {
    final properties = <PropertyListingModel>[];
    final distance = Distance();

    for (int i = 0; i < count; i++) {
      // Generate random offset (within 5km)
      final angle = _random.nextDouble() * 2 * pi;
      final distanceKm = _random.nextDouble() * 5;
      final offset = distance.offset(
        LatLng(latitude, longitude),
        distanceKm * 1000,
        angle * 180 / pi,
      );

      final propertyType = _propertyTypes[_random.nextInt(_propertyTypes.length)];
      final area = _areas[_random.nextInt(_areas.length)];
      
      // Generate realistic prices based on property type
      final basePrice = _getBasePrice(propertyType);
      final price = basePrice + (_random.nextDouble() * basePrice * 0.5);
      
      // Generate area
      final areaSqm = _getAreaForType(propertyType);
      
      // Generate bedrooms/bathrooms
      final bedrooms = _getBedroomsForType(propertyType);
      final bathrooms = bedrooms > 0 ? bedrooms - _random.nextInt(1) : 1;

      properties.add(PropertyListingModel(
        id: 'demo_${DateTime.now().millisecondsSinceEpoch}_$i',
        title: '$bedrooms BHK $propertyType in $area',
        description: 'Beautiful $bedrooms bedroom $propertyType located in prime $area. '
            'Well connected with all amenities nearby. Perfect for families.',
        price: price,
        priceCurrency: 'INR',
        areaSqm: areaSqm,
        bedrooms: bedrooms,
        bathrooms: bathrooms,
        propertyType: propertyType,
        location: offset,
        address: '$area, ${_getCityFromArea(area)}',
        city: _getCityFromArea(area),
        state: _getStateFromCity(_getCityFromArea(area)),
        country: 'India',
        imageUrl: 'https://picsum.photos/400/300?random=$i',
        sourceUrl: 'https://example.com/property/$i',
        source: 'demo',
        scrapedAt: DateTime.now(),
      ));
    }

    return properties;
  }

  double _getBasePrice(String propertyType) {
    switch (propertyType) {
      case 'flat':
      case 'apartment':
        return 3000000; // 30 Lakh
      case 'house':
        return 8000000; // 80 Lakh
      case 'villa':
        return 15000000; // 1.5 Crore
      case 'penthouse':
        return 25000000; // 2.5 Crore
      default:
        return 5000000; // 50 Lakh
    }
  }

  double _getAreaForType(String propertyType) {
    switch (propertyType) {
      case 'flat':
      case 'apartment':
        return 800 + _random.nextDouble() * 400; // 800-1200 sqm
      case 'house':
        return 1500 + _random.nextDouble() * 1000; // 1500-2500 sqm
      case 'villa':
        return 3000 + _random.nextDouble() * 2000; // 3000-5000 sqm
      case 'penthouse':
        return 2000 + _random.nextDouble() * 1500; // 2000-3500 sqm
      default:
        return 1000 + _random.nextDouble() * 500;
    }
  }

  int _getBedroomsForType(String propertyType) {
    switch (propertyType) {
      case 'flat':
      case 'apartment':
        return 1 + _random.nextInt(3); // 1-3 BHK
      case 'house':
        return 3 + _random.nextInt(2); // 3-4 BHK
      case 'villa':
        return 4 + _random.nextInt(2); // 4-5 BHK
      case 'penthouse':
        return 3 + _random.nextInt(2); // 3-4 BHK
      default:
        return 2 + _random.nextInt(2);
    }
  }

  String _getCityFromArea(String area) {
    if (['Connaught Place', 'Gurgaon', 'Noida', 'Dwarka', 'Rohini'].contains(area)) {
      return 'Delhi';
    } else if (['Andheri', 'Bandra', 'Powai', 'Thane', 'Navi Mumbai'].contains(area)) {
      return 'Mumbai';
    } else if (['Koramangala', 'Indiranagar', 'Whitefield', 'Marathahalli', 'HSR Layout'].contains(area)) {
      return 'Bangalore';
    }
    return 'Delhi';
  }

  String _getStateFromCity(String city) {
    switch (city) {
      case 'Delhi':
        return 'Delhi';
      case 'Mumbai':
        return 'Maharashtra';
      case 'Bangalore':
        return 'Karnataka';
      default:
        return 'Delhi';
    }
  }
}


