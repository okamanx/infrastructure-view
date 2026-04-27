import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class AreaHighlightLayer extends StatelessWidget {
  final LatLng? highlightLocation;
  final double radiusMeters;

  const AreaHighlightLayer({
    super.key,
    this.highlightLocation,
    this.radiusMeters = 1000,
  });

  @override
  Widget build(BuildContext context) {
    if (highlightLocation == null) {
      return const SizedBox.shrink();
    }

    // Create a circle polygon to highlight the area
    final circle = _createCircle(highlightLocation!, radiusMeters);

    return PolygonLayer(
      polygons: [
        Polygon(
          points: circle,
          color: Colors.blue.withOpacity(0.2),
          borderColor: Colors.blue,
          borderStrokeWidth: 3,
          isFilled: true,
        ),
      ],
    );
  }

  List<LatLng> _createCircle(LatLng center, double radiusMeters) {
    const int points = 64;
    final circle = <LatLng>[];
    final distance = Distance();

    for (int i = 0; i <= points; i++) {
      final angle = (i * 360 / points) * (3.14159 / 180);
      final point = distance.offset(
        center,
        radiusMeters,
        angle,
      );
      circle.add(point);
    }

    return circle;
  }
}


