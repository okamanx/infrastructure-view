import 'package:flutter/material.dart';
import '../models/land_model.dart';
import '../services/infrastructure_scoring_service.dart';

class InfrastructureMeter extends StatelessWidget {
  final LandModel land;

  const InfrastructureMeter({
    super.key,
    required this.land,
  });

  @override
  Widget build(BuildContext context) {
    final score = land.infraScore;
    final rating = InfrastructureScoringService.getInfrastructureRating(score);
    final color = InfrastructureScoringService.getInfrastructureColor(score);

    return Card(
      elevation: 8,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Infrastructure Score',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  rating,
                  style: TextStyle(
                    fontSize: 14,
                    color: Color(color),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Score Bar
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: score / 100,
                minHeight: 24,
                backgroundColor: Colors.grey[200],
                valueColor: AlwaysStoppedAnimation<Color>(Color(color)),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '$score/100',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextButton(
                  onPressed: () {
                    // Show detailed breakdown
                    _showBreakdown(context);
                  },
                  child: const Text('View Details'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showBreakdown(BuildContext context) {
    final breakdown = InfrastructureScoringService.getScoreBreakdown(land);

    showModalBottomSheet(
      context: context,
      builder: (context) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Infrastructure Breakdown',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            ...breakdown.entries.map((entry) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      entry.key.toUpperCase(),
                      style: const TextStyle(fontSize: 14),
                    ),
                    Text(
                      '${entry.value.toStringAsFixed(1)}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              );
            }),
            const SizedBox(height: 16),
            if (land.schoolDistanceMeters != null)
              Text('School: ${land.schoolDistanceMeters}m away'),
            if (land.hospitalDistanceMeters != null)
              Text('Hospital: ${land.hospitalDistanceMeters}m away'),
            if (land.marketDistanceMeters != null)
              Text('Market: ${land.marketDistanceMeters}m away'),
          ],
        ),
      ),
    );
  }
}


