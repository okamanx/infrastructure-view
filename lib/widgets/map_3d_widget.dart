import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'dart:math' as math;
import '../models/property_listing_model.dart';
import '../models/land_model.dart';
import 'property_marker_layer.dart';
import 'land_polygon_layer.dart';

/// Real 3D Map Widget with perspective transformation
class Map3DWidget extends StatefulWidget {
  final double latitude;
  final double longitude;
  final double zoom;
  final List<PropertyListingModel> properties;
  final List<LandModel> lands;
  final Function(LatLng)? onTap;
  final Function(double lat, double lng)? onCameraMove;
  final MapController mapController;

  const Map3DWidget({
    super.key,
    required this.latitude,
    required this.longitude,
    required this.zoom,
    required this.properties,
    required this.lands,
    required this.mapController,
    this.onTap,
    this.onCameraMove,
  });

  @override
  State<Map3DWidget> createState() => _Map3DWidgetState();
}

class _Map3DWidgetState extends State<Map3DWidget> with SingleTickerProviderStateMixin {
  double _tilt = 60.0; // 3D tilt angle
  double _rotation = 0.0;
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onPanUpdate: (details) {
        setState(() {
          _rotation += details.delta.dx * 0.5;
        });
      },
      onScaleUpdate: (details) {
        setState(() {
          _tilt = (_tilt + details.scale * 10).clamp(0.0, 90.0);
        });
      },
      child: Transform(
        alignment: Alignment.center,
        transform: Matrix4.identity()
          ..setEntry(3, 2, 0.001) // Perspective
          ..rotateX(_tilt * math.pi / 180) // Tilt
          ..rotateZ(_rotation * math.pi / 180), // Rotation
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.blue[100]!,
                Colors.green[100]!,
                Colors.brown[100]!,
              ],
            ),
          ),
          child: Stack(
            children: [
              // Base map with 3D effect
              FlutterMap(
                mapController: widget.mapController,
                options: MapOptions(
                  initialCenter: LatLng(widget.latitude, widget.longitude),
                  initialZoom: widget.zoom,
                  minZoom: 10,
                  maxZoom: 20,
                  onTap: (tapPosition, point) {
                    widget.onTap?.call(point);
                  },
                  onPositionChanged: (position, hasGesture) {
                    if (hasGesture && position.center != null) {
                      widget.onCameraMove?.call(
                        position.center!.latitude,
                        position.center!.longitude,
                      );
                    }
                  },
                ),
                children: [
                  // 3D-style terrain tiles
                  TileLayer(
                    urlTemplate: 'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.infrastructure.view',
                    subdomains: const ['a', 'b', 'c'],
                    maxZoom: 19,
                    tileProvider: NetworkTileProvider(),
                  ),
                  
                  // Land parcels with 3D elevation effect
                  LandPolygonLayer(lands: widget.lands),
                  
                  // Property markers with 3D effect
                  PropertyMarkerLayer(properties: widget.properties),
                ],
              ),
              
              // 3D controls
              Positioned(
                bottom: 20,
                right: 20,
                child: Column(
                  children: [
                    _build3DControlButton(
                      icon: Icons.rotate_right,
                      onPressed: () {
                        setState(() {
                          _rotation += 15;
                        });
                      },
                    ),
                    const SizedBox(height: 8),
                    _build3DControlButton(
                      icon: Icons.rotate_left,
                      onPressed: () {
                        setState(() {
                          _rotation -= 15;
                        });
                      },
                    ),
                    const SizedBox(height: 8),
                    _build3DControlButton(
                      icon: Icons.arrow_upward,
                      onPressed: () {
                        setState(() {
                          _tilt = (_tilt + 10).clamp(0, 90);
                        });
                      },
                    ),
                    const SizedBox(height: 8),
                    _build3DControlButton(
                      icon: Icons.arrow_downward,
                      onPressed: () {
                        setState(() {
                          _tilt = (_tilt - 10).clamp(0, 90);
                        });
                      },
                    ),
                  ],
                ),
              ),
              
              // 3D info
              Positioned(
                top: 20,
                left: 20,
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '3D View',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.blue[700],
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text('Tilt: ${_tilt.toStringAsFixed(0)}°'),
                        Text('Rotation: ${_rotation.toStringAsFixed(0)}°'),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _build3DControlButton({
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return FloatingActionButton(
      mini: true,
      onPressed: onPressed,
      backgroundColor: Colors.blue,
      child: Icon(icon, color: Colors.white),
    );
  }
}
