import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import '../models/property_listing_model.dart';

class PropertyMarkerLayer extends StatelessWidget {
  final List<PropertyListingModel> properties;

  const PropertyMarkerLayer({
    super.key,
    required this.properties,
  });

  @override
  Widget build(BuildContext context) {
    return MarkerLayer(
      markers: properties
          .where((property) => property.location != null)
          .map((property) {
        return Marker(
          point: property.location!,
          width: 40,
          height: 40,
          child: GestureDetector(
            onTap: () {
              _showPropertyInfo(context, property);
            },
            child: Container(
              decoration: BoxDecoration(
                color: Colors.blue,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Icon(
                Icons.home,
                color: Colors.white,
                size: 20,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  void _showPropertyInfo(BuildContext context, PropertyListingModel property) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (context, scrollController) => SingleChildScrollView(
          controller: scrollController,
          child: Container(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Property Image
                if (property.imageUrl != null)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      property.imageUrl!,
                      height: 200,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          height: 200,
                          color: Colors.grey[300],
                          child: const Icon(Icons.home, size: 60),
                        );
                      },
                    ),
                  ),
                const SizedBox(height: 16),
                
                // Title
                Text(
                  property.title,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                
                // Price
                if (property.price != null) ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Text(
                        '₹ ${_formatPrice(property.price!)}',
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                      if (property.priceCurrency != null)
                        Text(
                          ' ${property.priceCurrency}',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey[600],
                          ),
                        ),
                    ],
                  ),
                ],
                
                const SizedBox(height: 16),
                const Divider(),
                
                // Property Details Grid
                if (property.areaSqm != null || property.bedrooms != null || property.bathrooms != null) ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      if (property.areaSqm != null)
                        _buildDetailChip(
                          Icons.square_foot,
                          '${property.areaSqm!.toStringAsFixed(0)} sqm',
                        ),
                      if (property.bedrooms != null)
                        _buildDetailChip(
                          Icons.bed,
                          '${property.bedrooms} BHK',
                        ),
                      if (property.bathrooms != null)
                        _buildDetailChip(
                          Icons.bathtub,
                          '${property.bathrooms} Bath',
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                ],
                
                // Description
                if (property.description != null) ...[
                  Text(
                    'Description',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[800],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    property.description!,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[700],
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                
                // Address
                if (property.address != null) ...[
                  Row(
                    children: [
                      Icon(Icons.location_on, color: Colors.grey[600], size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          property.address!,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[700],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                ],
                
                // Property Type
                if (property.propertyType != null) ...[
                  Row(
                    children: [
                      Icon(Icons.category, color: Colors.grey[600], size: 20),
                      const SizedBox(width: 8),
                      Text(
                        'Type: ${property.propertyType!.toUpperCase()}',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[700],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                ],
                
                // Source
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.info_outline, color: Colors.grey[600], size: 20),
                        const SizedBox(width: 8),
                        Text(
                          'Source: ${property.source}',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                    ElevatedButton.icon(
                      onPressed: () {
                        // Open source URL
                      },
                      icon: const Icon(Icons.open_in_new, size: 18),
                      label: const Text('View Details'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDetailChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.blue[200]!),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: Colors.blue[700]),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.blue[900],
            ),
          ),
        ],
      ),
    );
  }

  String _formatPrice(double price) {
    if (price >= 10000000) {
      return '${(price / 10000000).toStringAsFixed(2)} Cr';
    } else if (price >= 100000) {
      return '${(price / 100000).toStringAsFixed(2)} L';
    } else {
      return price.toStringAsFixed(0);
    }
  }
}

