import 'package:equatable/equatable.dart';
import 'package:latlong2/latlong.dart';

enum LandStatus {
  available,           // 🟢 Available for Sale
  investment,          // 🔵 Investment Project
  underConstruction,   // 🟡 Under Construction
  sold,                // 🔴 Sold
}

extension LandStatusExtension on LandStatus {
  String get displayName {
    switch (this) {
      case LandStatus.available:
        return 'Available';
      case LandStatus.investment:
        return 'Investment Project';
      case LandStatus.underConstruction:
        return 'Under Construction';
      case LandStatus.sold:
        return 'Sold';
    }
  }
  
  String get emoji {
    switch (this) {
      case LandStatus.available:
        return '🟢';
      case LandStatus.investment:
        return '🔵';
      case LandStatus.underConstruction:
        return '🟡';
      case LandStatus.sold:
        return '🔴';
    }
  }
}

class LandModel extends Equatable {
  final String id;
  final String parcelId;
  final List<LatLng> polygon; // GeoJSON polygon coordinates
  final LatLng centroid;
  final double areaSqm;
  final double? price;
  final LandStatus status;
  final String? ownerName;
  final String? ownerContact;
  final bool isPublic;
  
  // Infrastructure Scores
  final int infraScore; // 0-100
  final int roadAccessScore;
  final int waterScore;
  final int electricityScore;
  final int internetScore;
  final int? schoolDistanceMeters;
  final int? hospitalDistanceMeters;
  final int? marketDistanceMeters;
  
  final DateTime createdAt;
  final DateTime updatedAt;

  const LandModel({
    required this.id,
    required this.parcelId,
    required this.polygon,
    required this.centroid,
    required this.areaSqm,
    this.price,
    required this.status,
    this.ownerName,
    this.ownerContact,
    this.isPublic = true,
    this.infraScore = 0,
    this.roadAccessScore = 0,
    this.waterScore = 0,
    this.electricityScore = 0,
    this.internetScore = 0,
    this.schoolDistanceMeters,
    this.hospitalDistanceMeters,
    this.marketDistanceMeters,
    required this.createdAt,
    required this.updatedAt,
  });

  factory LandModel.fromJson(Map<String, dynamic> json) {
    // Parse polygon from GeoJSON format
    List<LatLng> polygon = [];
    if (json['geo_polygon'] != null) {
      // Handle PostGIS geography format or GeoJSON
      final coords = json['geo_polygon'];
      if (coords is Map && coords['coordinates'] != null) {
        final coordinates = coords['coordinates'][0] as List;
        polygon = coordinates.map((coord) => LatLng(coord[1], coord[0])).toList();
      }
    }
    
    // Parse centroid
    LatLng centroid = const LatLng(0, 0);
    if (json['centroid'] != null) {
      final cent = json['centroid'];
      if (cent is Map && cent['coordinates'] != null) {
        final coords = cent['coordinates'] as List;
        centroid = LatLng(coords[1], coords[0]);
      }
    }

    return LandModel(
      id: json['id'] as String,
      parcelId: json['parcel_id'] as String,
      polygon: polygon,
      centroid: centroid,
      areaSqm: (json['area_sqm'] as num).toDouble(),
      price: json['price'] != null ? (json['price'] as num).toDouble() : null,
      status: _parseStatus(json['status'] as String),
      ownerName: json['owner_name'] as String?,
      ownerContact: json['owner_contact'] as String?,
      isPublic: json['is_public'] ?? true,
      infraScore: json['infra_score'] as int? ?? 0,
      roadAccessScore: json['road_access_score'] as int? ?? 0,
      waterScore: json['water_score'] as int? ?? 0,
      electricityScore: json['electricity_score'] as int? ?? 0,
      internetScore: json['internet_score'] as int? ?? 0,
      schoolDistanceMeters: json['school_distance_meters'] as int?,
      hospitalDistanceMeters: json['hospital_distance_meters'] as int?,
      marketDistanceMeters: json['market_distance_meters'] as int?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  static LandStatus _parseStatus(String status) {
    switch (status) {
      case 'available':
        return LandStatus.available;
      case 'investment':
        return LandStatus.investment;
      case 'under_construction':
        return LandStatus.underConstruction;
      case 'sold':
        return LandStatus.sold;
      default:
        return LandStatus.available;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'parcel_id': parcelId,
      'area_sqm': areaSqm,
      'price': price,
      'status': status.name,
      'owner_name': ownerName,
      'owner_contact': ownerContact,
      'is_public': isPublic,
      'infra_score': infraScore,
    };
  }

  @override
  List<Object?> get props => [
        id,
        parcelId,
        polygon,
        centroid,
        areaSqm,
        price,
        status,
        infraScore,
      ];
}

