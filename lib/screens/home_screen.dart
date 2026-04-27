import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../providers/land_provider.dart';
import '../providers/map_provider.dart';
import '../providers/property_provider.dart';
import '../models/land_model.dart';
import '../models/property_listing_model.dart';
import 'land_detail_screen.dart';
import '../widgets/land_polygon_layer.dart';
import '../widgets/infrastructure_meter.dart';
import '../widgets/property_marker_layer.dart';
import '../widgets/area_search_bar.dart';
import '../widgets/area_highlight_layer.dart';
import '../widgets/map_3d_widget.dart';
import '../widgets/area_info_panel.dart';
import '../services/area_search_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final MapController _mapController = MapController();

  @override
  void initState() {
    super.initState();
    _loadInitialLands();
  }

  void _loadInitialLands() {
    final mapProvider = Provider.of<MapProvider>(context, listen: false);
    final landProvider = Provider.of<LandProvider>(context, listen: false);
    final propertyProvider = Provider.of<PropertyProvider>(context, listen: false);
    
    final bounds = mapProvider.getBounds();
    landProvider.fetchLandsInBounds(
      minLat: bounds['minLat']!,
      maxLat: bounds['maxLat']!,
      minLng: bounds['minLng']!,
      maxLng: bounds['maxLng']!,
    );
    
    // Scrape properties near current location
    propertyProvider.scrapePropertiesNearLocation(
      latitude: mapProvider.latitude,
      longitude: mapProvider.longitude,
      radiusKm: 5.0,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Infrastructure View'),
        elevation: 0,
        actions: [
          Consumer<MapProvider>(
            builder: (context, mapProvider, _) {
              return IconButton(
                icon: Icon(
                  mapProvider.is3DMode ? Icons.map : Icons.layers,
                ),
                onPressed: () {
                  mapProvider.toggle3DMode();
                  // TODO: Switch between 2D and 3D map views
                },
                tooltip: mapProvider.is3DMode ? 'Switch to 2D' : 'Switch to 3D',
              );
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          // Map View
          Consumer3<MapProvider, LandProvider, PropertyProvider>(
            builder: (context, mapProvider, landProvider, propertyProvider, _) {
              // Show 3D map if 3D mode is enabled
              if (mapProvider.is3DMode) {
                return Map3DWidget(
                  latitude: mapProvider.latitude,
                  longitude: mapProvider.longitude,
                  zoom: mapProvider.zoom,
                  properties: propertyProvider.properties,
                  lands: landProvider.lands,
                  mapController: _mapController,
                  onTap: (point) {
                    final tappedLand = _findLandAtPoint(point, landProvider.lands);
                    if (tappedLand != null) {
                      mapProvider.setTappedLand(tappedLand);
                      landProvider.selectLand(tappedLand);
                      _showLandDetail(tappedLand);
                    }
                  },
                  onCameraMove: (lat, lng) {
                    mapProvider.updatePosition(lat, lng);
                    final bounds = mapProvider.getBounds();
                    landProvider.fetchLandsInBounds(
                      minLat: bounds['minLat']!,
                      maxLat: bounds['maxLat']!,
                      minLng: bounds['minLng']!,
                      maxLng: bounds['maxLng']!,
                    );
                    propertyProvider.scrapePropertiesNearLocation(
                      latitude: lat,
                      longitude: lng,
                      radiusKm: 5.0,
                    );
                  },
                );
              }

              // 2D Map
              return FlutterMap(
                mapController: _mapController,
                options: MapOptions(
                  initialCenter: LatLng(
                    mapProvider.latitude,
                    mapProvider.longitude,
                  ),
                  initialZoom: mapProvider.zoom,
                  minZoom: 10,
                  maxZoom: 18,
                  onPositionChanged: (position, hasGesture) {
                    if (hasGesture && position.center != null && position.zoom != null) {
                      mapProvider.updatePosition(
                        position.center!.latitude,
                        position.center!.longitude,
                      );
                      mapProvider.updateZoom(position.zoom!);
                      
                      // Load lands for new bounds
                      final bounds = mapProvider.getBounds();
                      landProvider.fetchLandsInBounds(
                        minLat: bounds['minLat']!,
                        maxLat: bounds['maxLat']!,
                        minLng: bounds['minLng']!,
                        maxLng: bounds['maxLng']!,
                      );
                      
                      // Scrape properties for new location
                      final propertyProvider = Provider.of<PropertyProvider>(context, listen: false);
                      propertyProvider.scrapePropertiesNearLocation(
                        latitude: position.center!.latitude,
                        longitude: position.center!.longitude,
                        radiusKm: 5.0,
                      );
                      
                      // Show area info panel after a delay
                      Future.delayed(const Duration(milliseconds: 500), () {
                        if (mounted) {
                          _showAreaInfoPanel(
                            context,
                            position.center!.latitude,
                            position.center!.longitude,
                            propertyProvider.properties,
                            landProvider.lands,
                          );
                        }
                      });
                    }
                  },
                  onTap: (tapPosition, point) {
                    // Find tapped land parcel
                    final tappedLand = _findLandAtPoint(point, landProvider.lands);
                    if (tappedLand != null) {
                      mapProvider.setTappedLand(tappedLand);
                      landProvider.selectLand(tappedLand);
                      _showLandDetail(tappedLand);
                    } else {
                      mapProvider.clearTappedLand();
                      landProvider.clearSelection();
                    }
                  },
                ),
                children: [
                  // OpenStreetMap Tile Layer
                  TileLayer(
                    urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.infrastructure.view',
                    maxZoom: 19,
                  ),
                  
                  // Land Parcels Layer
                  LandPolygonLayer(
                    lands: landProvider.lands,
                  ),
                  
                  // Property Listings Markers
                  Consumer<PropertyProvider>(
                    builder: (context, propertyProvider, _) {
                      return PropertyMarkerLayer(
                        properties: propertyProvider.properties,
                      );
                    },
                  ),
                  
                  // Highlight searched area
                  Consumer<MapProvider>(
                    builder: (context, mapProvider, _) {
                      return AreaHighlightLayer(
                        highlightLocation: mapProvider.highlightedArea,
                        radiusMeters: 1000,
                      );
                    },
                  ),
                ],
              );
            },
          ),
          
          // Property Scraping Status
          Consumer<PropertyProvider>(
            builder: (context, propertyProvider, _) {
              if (propertyProvider.isScraping) {
                return Positioned(
                  top: 100,
                  left: 16,
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                          const SizedBox(width: 8),
                          const Text('Scraping properties...'),
                        ],
                      ),
                    ),
                  ),
                );
              }
              if (propertyProvider.properties.isNotEmpty) {
                return Positioned(
                  top: 100,
                  left: 16,
                  child: Card(
                    color: Colors.green[50],
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.home, color: Colors.green[700], size: 20),
                          const SizedBox(width: 8),
                          Text(
                            '${propertyProvider.properties.length} properties found',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.green[700],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }
              return const SizedBox.shrink();
            },
          ),

          // Search Bar
          Consumer2<MapProvider, PropertyProvider>(
            builder: (context, mapProvider, propertyProvider, _) {
              return Positioned(
                top: 16,
                left: 16,
                right: 16,
                child: AreaSearchBar(
                  mapProvider: mapProvider,
                  propertyProvider: propertyProvider,
                ),
              );
            },
          ),

          // Status Legend
          Positioned(
            top: 100,
            right: 16,
            child: _buildStatusLegend(),
          ),

          // Infrastructure Meter (if land selected)
          Consumer<LandProvider>(
            builder: (context, landProvider, _) {
              if (landProvider.selectedLand != null) {
                return Positioned(
                  bottom: 16,
                  left: 16,
                  right: 16,
                  child: InfrastructureMeter(
                    land: landProvider.selectedLand!,
                  ),
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
    );
  }

  LandModel? _findLandAtPoint(LatLng point, List<LandModel> lands) {
    // Simple point-in-polygon check
    // In production, use a proper spatial library
    for (final land in lands) {
      if (_isPointInPolygon(point, land.polygon)) {
        return land;
      }
    }
    return null;
  }

  bool _isPointInPolygon(LatLng point, List<LatLng> polygon) {
    // Ray casting algorithm for point-in-polygon
    bool inside = false;
    for (int i = 0, j = polygon.length - 1; i < polygon.length; j = i++) {
      final xi = polygon[i].longitude;
      final yi = polygon[i].latitude;
      final xj = polygon[j].longitude;
      final yj = polygon[j].latitude;

      final intersect = ((yi > point.latitude) != (yj > point.latitude)) &&
          (point.longitude < (xj - xi) * (point.latitude - yi) / (yj - yi) + xi);
      if (intersect) inside = !inside;
    }
    return inside;
  }

  void _showLandDetail(LandModel land) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => LandDetailScreen(land: land),
      ),
    );
  }

  void _showAreaInfoPanel(
    BuildContext context,
    double latitude,
    double longitude,
    List<PropertyListingModel> properties,
    List<LandModel> lands,
  ) async {
    final areaSearchService = AreaSearchService();
    final areaDetails = await areaSearchService.getAreaDetails(
      LatLng(latitude, longitude),
    );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AreaInfoPanel(
        latitude: latitude,
        longitude: longitude,
        properties: properties,
        lands: lands,
        areaDetails: areaDetails,
      ),
    );
  }

  Widget _buildStatusLegend() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Status',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 8),
            _buildLegendItem('🟢', 'Available', Colors.green),
            _buildLegendItem('🔵', 'Investment', Colors.blue),
            _buildLegendItem('🟡', 'Construction', Colors.amber),
            _buildLegendItem('🔴', 'Sold', Colors.red),
          ],
        ),
      ),
    );
  }

  Widget _buildLegendItem(String emoji, String label, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 16)),
          const SizedBox(width: 8),
          Container(
            width: 16,
            height: 16,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(fontSize: 12),
          ),
        ],
      ),
    );
  }
}

