import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import '../models/land_model.dart';
import '../providers/land_provider.dart';

class LandPolygonLayer extends StatelessWidget {
  final List<LandModel> lands;

  const LandPolygonLayer({
    super.key,
    required this.lands,
  });

  @override
  Widget build(BuildContext context) {
    return PolygonLayer(
      polygons: lands.map((land) {
        return Polygon(
          points: land.polygon,
          color: Color(LandProvider.getStatusColor(land.status)).withOpacity(0.5),
          borderColor: Color(LandProvider.getStatusColor(land.status)),
          borderStrokeWidth: 2,
          isFilled: true,
        );
      }).toList(),
    );
  }
}

