import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:html/parser.dart' as html_parser;
import 'package:html/dom.dart' as html_dom;
import 'package:latlong2/latlong.dart';
import '../models/property_listing_model.dart';
import 'demo_property_service.dart';

/// Real-time Property Scraping Service
/// 
/// Scrapes property listings from various real estate websites
/// Note: Respect robots.txt and rate limits. This is for educational purposes.
class PropertyScraperService {
  final _distance = Distance();
  final _demoService = DemoPropertyService();

  /// Scrape properties near a location
  Future<List<PropertyListingModel>> scrapePropertiesNearLocation({
    required double latitude,
    required double longitude,
    required double radiusKm,
    String? city,
  }) async {
    final List<PropertyListingModel> allProperties = [];

    try {
      // Scrape from multiple sources
      final results = await Future.wait([
        _scrape99Acres(latitude, longitude, city: city),
        _scrapeMagicBricks(latitude, longitude, city: city),
        _scrapeHousing(latitude, longitude, city: city),
        _scrapeCommonFloor(latitude, longitude, city: city),
      ]);

      for (final properties in results) {
        allProperties.addAll(properties);
      }

      // Filter by radius
      final filtered = allProperties.where((property) {
        if (property.location == null) return false;
        final distance = _distance.as(
          LengthUnit.Kilometer,
          LatLng(latitude, longitude),
          property.location!,
        );
        return distance <= radiusKm;
      }).toList();

      // If no properties found from scraping, use demo data
      if (filtered.isEmpty) {
        print('No properties scraped, using demo data');
        return _demoService.generateDemoProperties(
          latitude: latitude,
          longitude: longitude,
          count: 15,
        );
      }

      return filtered;
    } catch (e) {
      print('Error scraping properties: $e, using demo data');
      // Return demo data on error
      return _demoService.generateDemoProperties(
        latitude: latitude,
        longitude: longitude,
        count: 15,
      );
    }
  }

  /// Scrape from 99acres.com
  Future<List<PropertyListingModel>> _scrape99Acres(
    double lat,
    double lng, {
    String? city,
  }) async {
    try {
      // 99acres API endpoint (if available) or web scraping
      final cityName = city ?? 'delhi';
      final url = Uri.parse(
        'https://www.99acres.com/search/property/buy/$cityName?keyword=$cityName',
      );

      final response = await http.get(
        url,
        headers: {
          'User-Agent':
              'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36',
        },
      );

      if (response.statusCode != 200) {
        return [];
      }

      final document = html_parser.parse(response.body);
      final properties = <PropertyListingModel>[];

      // Parse property listings (adjust selectors based on actual HTML structure)
      final listings = document.querySelectorAll('.srpTuple__tupleContainer');

      for (var i = 0; i < listings.length && i < 20; i++) {
        final listing = listings[i];
        try {
          final property = _parse99AcresListing(listing, lat, lng);
          if (property != null) {
            properties.add(property);
          }
        } catch (e) {
          print('Error parsing 99acres listing: $e');
        }
      }

      return properties;
    } catch (e) {
      print('Error scraping 99acres: $e');
      return [];
    }
  }

  PropertyListingModel? _parse99AcresListing(
    html_dom.Element element,
    double lat,
    double lng,
  ) {
    try {
      final titleElement = element.querySelector('.srpTuple__propertyName');
      final title = titleElement?.text.trim() ?? 'Property';

      final priceElement = element.querySelector('.srpTuple__propertyPrice');
      final priceText = priceElement?.text.trim() ?? '';
      final price = _parsePrice(priceText);

      final areaElement = element.querySelector('.srpTuple__propertyArea');
      final areaSqm = _parseArea(areaElement?.text.trim() ?? '');

      final linkElement = element.querySelector('a');
      final sourceUrl = linkElement?.attributes['href'] ?? '';
      final fullUrl = sourceUrl.startsWith('http')
          ? sourceUrl
          : 'https://www.99acres.com$sourceUrl';

      final imageElement = element.querySelector('img');
      final imageUrl = imageElement?.attributes['src'] ?? '';

      return PropertyListingModel(
        id: '99acres_${DateTime.now().millisecondsSinceEpoch}_${title.hashCode}',
        title: title,
        price: price,
        priceCurrency: 'INR',
        areaSqm: areaSqm,
        propertyType: 'flat',
        location: LatLng(lat, lng), // Approximate location
        sourceUrl: fullUrl,
        source: '99acres',
        imageUrl: imageUrl,
        scrapedAt: DateTime.now(),
      );
    } catch (e) {
      return null;
    }
  }

  /// Scrape from MagicBricks
  Future<List<PropertyListingModel>> _scrapeMagicBricks(
    double lat,
    double lng, {
    String? city,
  }) async {
    try {
      final cityName = city ?? 'delhi';
      final url = Uri.parse(
        'https://www.magicbricks.com/property-for-sale/residential-real-estate?proptype=Multistorey-Apartment,Builder-Floor-Apartment,Penthouse,Studio-Apartment&cityName=$cityName',
      );

      final response = await http.get(
        url,
        headers: {
          'User-Agent':
              'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36',
        },
      );

      if (response.statusCode != 200) {
        return [];
      }

      final document = html_parser.parse(response.body);
      final properties = <PropertyListingModel>[];

      final listings = document.querySelectorAll('.mb-srp__list');

      for (var i = 0; i < listings.length && i < 20; i++) {
        final listing = listings[i];
        try {
          final property = _parseMagicBricksListing(listing, lat, lng);
          if (property != null) {
            properties.add(property);
          }
        } catch (e) {
          print('Error parsing MagicBricks listing: $e');
        }
      }

      return properties;
    } catch (e) {
      print('Error scraping MagicBricks: $e');
      return [];
    }
  }

  PropertyListingModel? _parseMagicBricksListing(
    html_dom.Element element,
    double lat,
    double lng,
  ) {
    try {
      final titleElement = element.querySelector('.mb-srp__card--title');
      final title = titleElement?.text.trim() ?? 'Property';

      final priceElement = element.querySelector('.mb-srp__card--price');
      final priceText = priceElement?.text.trim() ?? '';
      final price = _parsePrice(priceText);

      final areaElement = element.querySelector('.mb-srp__card--summary__value');
      final areaSqm = _parseArea(areaElement?.text.trim() ?? '');

      final linkElement = element.querySelector('a');
      final sourceUrl = linkElement?.attributes['href'] ?? '';
      final fullUrl = sourceUrl.startsWith('http')
          ? sourceUrl
          : 'https://www.magicbricks.com$sourceUrl';

      return PropertyListingModel(
        id: 'magicbricks_${DateTime.now().millisecondsSinceEpoch}_${title.hashCode}',
        title: title,
        price: price,
        priceCurrency: 'INR',
        areaSqm: areaSqm,
        propertyType: 'flat',
        location: LatLng(lat, lng),
        sourceUrl: fullUrl,
        source: 'magicbricks',
        scrapedAt: DateTime.now(),
      );
    } catch (e) {
      return null;
    }
  }

  /// Scrape from Housing.com
  Future<List<PropertyListingModel>> _scrapeHousing(
    double lat,
    double lng, {
    String? city,
  }) async {
    try {
      // Use Housing.com API if available, otherwise scrape
      final cityName = city ?? 'delhi';
      final url = Uri.parse(
        'https://www.housing.com/buy/search/$cityName',
      );

      final response = await http.get(
        url,
        headers: {
          'User-Agent':
              'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36',
        },
      );

      if (response.statusCode != 200) {
        return [];
      }

      // Parse JSON response if API, or HTML if scraping
      try {
        final jsonData = jsonDecode(response.body);
        return _parseHousingJson(jsonData, lat, lng);
      } catch (_) {
        // Fallback to HTML parsing
        final document = html_parser.parse(response.body);
        return _parseHousingHtml(document, lat, lng);
      }
    } catch (e) {
      print('Error scraping Housing: $e');
      return [];
    }
  }

  List<PropertyListingModel> _parseHousingJson(
    Map<String, dynamic> json,
    double lat,
    double lng,
  ) {
    final properties = <PropertyListingModel>[];
    // Implement JSON parsing based on Housing.com API structure
    return properties;
  }

  List<PropertyListingModel> _parseHousingHtml(html_dom.Document document, double lat, double lng) {
    final properties = <PropertyListingModel>[];
    // Implement HTML parsing based on Housing.com structure
    // This is a placeholder - adjust selectors based on actual HTML
    return properties;
  }

  /// Scrape from CommonFloor
  Future<List<PropertyListingModel>> _scrapeCommonFloor(
    double lat,
    double lng, {
    String? city,
  }) async {
    // Similar implementation
    return [];
  }

  /// Parse price from text (e.g., "₹ 50 Lakh" -> 5000000)
  double? _parsePrice(String priceText) {
    try {
      final cleanText = priceText
          .replaceAll(RegExp(r'[₹,\s]'), '')
          .toLowerCase();

      if (cleanText.contains('lakh') || cleanText.contains('lac')) {
        final number = double.tryParse(
          cleanText.replaceAll(RegExp(r'[^\d.]'), ''),
        );
        return number != null ? number * 100000 : null;
      } else if (cleanText.contains('crore')) {
        final number = double.tryParse(
          cleanText.replaceAll(RegExp(r'[^\d.]'), ''),
        );
        return number != null ? number * 10000000 : null;
      } else {
        return double.tryParse(cleanText.replaceAll(RegExp(r'[^\d.]'), ''));
      }
    } catch (e) {
      return null;
    }
  }

  /// Parse area from text (e.g., "1200 sqft" -> 111.48 sqm)
  double? _parseArea(String areaText) {
    try {
      final cleanText = areaText.toLowerCase();
      final number = double.tryParse(
        cleanText.replaceAll(RegExp(r'[^\d.]'), ''),
      );

      if (number == null) return null;

      if (cleanText.contains('sqft') || cleanText.contains('sq ft')) {
        return number * 0.092903; // Convert sqft to sqm
      } else if (cleanText.contains('sqm') || cleanText.contains('sq m')) {
        return number;
      } else {
        return number; // Assume sqm
      }
    } catch (e) {
      return null;
    }
  }

  /// Alternative: Use public APIs for property data
  Future<List<PropertyListingModel>> fetchFromPublicAPI({
    required double latitude,
    required double longitude,
    required double radiusKm,
  }) async {
    // Use OpenStreetMap Nominatim or other public APIs
    // This is a placeholder - implement based on available APIs
    return [];
  }
}

