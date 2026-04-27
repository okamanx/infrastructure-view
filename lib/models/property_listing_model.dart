import 'package:equatable/equatable.dart';
import 'package:latlong2/latlong.dart';

class PropertyListingModel extends Equatable {
  final String id;
  final String title;
  final String? description;
  final double? price;
  final String? priceCurrency;
  final double? areaSqm;
  final int? bedrooms;
  final int? bathrooms;
  final String? propertyType; // 'flat', 'house', 'apartment', 'villa', etc.
  final LatLng? location;
  final String? address;
  final String? city;
  final String? state;
  final String? country;
  final String? imageUrl;
  final String sourceUrl; // URL where listing was found
  final String source; // '99acres', 'magicbricks', 'housing', etc.
  final DateTime? listedDate;
  final DateTime scrapedAt;

  const PropertyListingModel({
    required this.id,
    required this.title,
    this.description,
    this.price,
    this.priceCurrency,
    this.areaSqm,
    this.bedrooms,
    this.bathrooms,
    this.propertyType,
    this.location,
    this.address,
    this.city,
    this.state,
    this.country,
    this.imageUrl,
    required this.sourceUrl,
    required this.source,
    this.listedDate,
    required this.scrapedAt,
  });

  factory PropertyListingModel.fromJson(Map<String, dynamic> json) {
    LatLng? location;
    if (json['latitude'] != null && json['longitude'] != null) {
      location = LatLng(
        (json['latitude'] as num).toDouble(),
        (json['longitude'] as num).toDouble(),
      );
    }

    return PropertyListingModel(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String?,
      price: json['price'] != null ? (json['price'] as num).toDouble() : null,
      priceCurrency: json['price_currency'] as String?,
      areaSqm: json['area_sqm'] != null ? (json['area_sqm'] as num).toDouble() : null,
      bedrooms: json['bedrooms'] as int?,
      bathrooms: json['bathrooms'] as int?,
      propertyType: json['property_type'] as String?,
      location: location,
      address: json['address'] as String?,
      city: json['city'] as String?,
      state: json['state'] as String?,
      country: json['country'] as String?,
      imageUrl: json['image_url'] as String?,
      sourceUrl: json['source_url'] as String,
      source: json['source'] as String,
      listedDate: json['listed_date'] != null
          ? DateTime.parse(json['listed_date'] as String)
          : null,
      scrapedAt: DateTime.parse(json['scraped_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'price': price,
      'price_currency': priceCurrency,
      'area_sqm': areaSqm,
      'bedrooms': bedrooms,
      'bathrooms': bathrooms,
      'property_type': propertyType,
      'latitude': location?.latitude,
      'longitude': location?.longitude,
      'address': address,
      'city': city,
      'state': state,
      'country': country,
      'image_url': imageUrl,
      'source_url': sourceUrl,
      'source': source,
      'listed_date': listedDate?.toIso8601String(),
      'scraped_at': scrapedAt.toIso8601String(),
    };
  }

  @override
  List<Object?> get props => [
        id,
        title,
        price,
        location,
        sourceUrl,
        source,
      ];
}


