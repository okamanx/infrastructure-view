import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/property_listing_model.dart';
import '../models/land_model.dart';
import '../services/infrastructure_scoring_service.dart';
import '../providers/land_provider.dart';

class AreaInfoPanel extends StatelessWidget {
  final double latitude;
  final double longitude;
  final List<PropertyListingModel> properties;
  final List<LandModel> lands;
  final Map<String, dynamic>? areaDetails;

  const AreaInfoPanel({
    super.key,
    required this.latitude,
    required this.longitude,
    required this.properties,
    required this.lands,
    this.areaDetails,
  });

  @override
  Widget build(BuildContext context) {
    // Calculate average infrastructure score
    final avgInfraScore = lands.isNotEmpty
        ? (lands.map((l) => l.infraScore).reduce((a, b) => a + b) / lands.length)
        : 0;

    return DraggableScrollableSheet(
      initialChildSize: 0.4,
      minChildSize: 0.2,
      maxChildSize: 0.9,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 10,
                offset: const Offset(0, -5),
              ),
            ],
          ),
          child: Column(
            children: [
              // Drag handle
              Container(
                margin: const EdgeInsets.only(top: 12, bottom: 8),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              
              // Content
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.all(16),
                  children: [
                    // Area Info Header
                    _buildSectionHeader('Area Information', Icons.location_on),
                    const SizedBox(height: 12),
                    if (areaDetails != null) ...[
                      if (areaDetails!['address'] != null)
                        _buildInfoRow('Address', areaDetails!['address']),
                      if (areaDetails!['city'] != null)
                        _buildInfoRow('City', areaDetails!['city']),
                      if (areaDetails!['state'] != null)
                        _buildInfoRow('State', areaDetails!['state']),
                    ],
                    _buildInfoRow('Coordinates', 
                      '${latitude.toStringAsFixed(6)}, ${longitude.toStringAsFixed(6)}'),
                    const SizedBox(height: 8),
                    
                    // Infrastructure Score
                    _buildSectionHeader('Infrastructure Score', Icons.assessment),
                    const SizedBox(height: 12),
                    _buildInfrastructureCard(avgInfraScore.toInt()),
                    const SizedBox(height: 16),
                    
                    // Properties
                    _buildSectionHeader(
                      'Properties (${properties.length})',
                      Icons.home,
                    ),
                    const SizedBox(height: 12),
                    if (properties.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(16),
                        child: Text(
                          'No properties found in this area',
                          style: TextStyle(color: Colors.grey),
                        ),
                      )
                    else
                      ...properties.take(5).map((property) => 
                        _buildPropertyCard(property, context)
                      ),
                    if (properties.length > 5)
                      Padding(
                        padding: const EdgeInsets.all(8),
                        child: Text(
                          'And ${properties.length - 5} more properties...',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ),
                    
                    const SizedBox(height: 16),
                    
                    // Land Parcels
                    if (lands.isNotEmpty) ...[
                      _buildSectionHeader('Land Parcels (${lands.length})', Icons.map),
                      const SizedBox(height: 12),
                      ...lands.take(3).map((land) => _buildLandCard(land, context)),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: Colors.blue[700], size: 20),
        const SizedBox(width: 8),
        Text(
          title,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.grey[800],
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfrastructureCard(int score) {
    final rating = InfrastructureScoringService.getInfrastructureRating(score);
    final color = InfrastructureScoringService.getInfrastructureColor(score);
    
    return Card(
      color: Color(color).withOpacity(0.1),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  rating,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(color),
                  ),
                ),
                Text(
                  '$score/100',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(color),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: score / 100,
                minHeight: 8,
                backgroundColor: Colors.grey[200],
                valueColor: AlwaysStoppedAnimation<Color>(Color(color)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPropertyCard(PropertyListingModel property, BuildContext context) {
    final currencyFormat = NumberFormat.currency(symbol: '₹', decimalDigits: 0);
    
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () {
          // Show property details
        },
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Property Image
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: property.imageUrl != null
                    ? Image.network(
                        property.imageUrl!,
                        width: 80,
                        height: 80,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          width: 80,
                          height: 80,
                          color: Colors.grey[300],
                          child: const Icon(Icons.home),
                        ),
                      )
                    : Container(
                        width: 80,
                        height: 80,
                        color: Colors.grey[300],
                        child: const Icon(Icons.home),
                      ),
              ),
              const SizedBox(width: 12),
              // Property Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      property.title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    if (property.price != null)
                      Text(
                        currencyFormat.format(property.price),
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.green[700],
                        ),
                      ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        if (property.bedrooms != null)
                          _buildPropertyChip('${property.bedrooms} BHK'),
                        if (property.areaSqm != null) ...[
                          const SizedBox(width: 8),
                          _buildPropertyChip('${property.areaSqm!.toStringAsFixed(0)} sqm'),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPropertyChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          color: Colors.blue[900],
        ),
      ),
    );
  }

  Widget _buildLandCard(LandModel land, BuildContext context) {
    final currencyFormat = NumberFormat.currency(symbol: '₹', decimalDigits: 0);
    
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: Color(LandProvider.getStatusColor(land.status)).withOpacity(0.2),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Center(
            child: Text(
              land.status.emoji,
              style: const TextStyle(fontSize: 24),
            ),
          ),
        ),
        title: Text(
          land.parcelId,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Infra Score: ${land.infraScore}/100'),
            if (land.price != null)
              Text(currencyFormat.format(land.price)),
          ],
        ),
        trailing: IconButton(
          icon: const Icon(Icons.arrow_forward_ios, size: 16),
          onPressed: () {
            // Show land details
          },
        ),
      ),
    );
  }
}

