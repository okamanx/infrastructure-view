import 'package:flutter/material.dart';
import '../services/area_search_service.dart';
import '../providers/map_provider.dart';
import '../providers/property_provider.dart';
import '../widgets/area_info_panel.dart';
import '../providers/land_provider.dart';
import 'package:provider/provider.dart';

class AreaSearchBar extends StatefulWidget {
  final MapProvider mapProvider;
  final PropertyProvider propertyProvider;

  const AreaSearchBar({
    super.key,
    required this.mapProvider,
    required this.propertyProvider,
  });

  @override
  State<AreaSearchBar> createState() => _AreaSearchBarState();
}

class _AreaSearchBarState extends State<AreaSearchBar> {
  final TextEditingController _searchController = TextEditingController();
  final AreaSearchService _searchService = AreaSearchService();
  bool _isSearching = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _performSearch(String query) async {
    if (query.trim().isEmpty) return;

    setState(() {
      _isSearching = true;
    });

    try {
      final areaInfo = await _searchService.searchArea(query);
      
      if (areaInfo != null) {
        // Move map to location
        widget.mapProvider.updatePosition(
          areaInfo.location.latitude,
          areaInfo.location.longitude,
        );
        widget.mapProvider.updateZoom(15.0);
        
        // Highlight the area
        widget.mapProvider.setHighlightedArea(areaInfo.location);

        // Get area details
        final details = await _searchService.getAreaDetails(areaInfo.location);

        // Scrape properties for this area
        await widget.propertyProvider.scrapePropertiesNearLocation(
          latitude: areaInfo.location.latitude,
          longitude: areaInfo.location.longitude,
          radiusKm: 5.0,
          city: areaInfo.city,
        );

        // Wait a bit for properties to load, then show area details
        await Future.delayed(const Duration(milliseconds: 500));
        
        // Show area details with properties
        _showAreaDetails(areaInfo, details);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Area not found. Please try a different search.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error searching: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        _isSearching = false;
      });
    }
  }

  void _showAreaDetails(AreaInfo areaInfo, Map<String, dynamic> details) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    areaInfo.name,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (details['address'] != null) ...[
              _buildDetailRow(Icons.location_on, 'Address', details['address']),
            ],
            if (details['city'] != null) ...[
              _buildDetailRow(Icons.location_city, 'City', details['city']),
            ],
            if (details['state'] != null) ...[
              _buildDetailRow(Icons.map, 'State', details['state']),
            ],
            if (details['country'] != null) ...[
              _buildDetailRow(Icons.public, 'Country', details['country']),
            ],
            if (details['postal_code'] != null) ...[
              _buildDetailRow(Icons.mail, 'Postal Code', details['postal_code']),
            ],
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 8),
            Text(
              'Coordinates',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Lat: ${areaInfo.location.latitude.toStringAsFixed(6)}, '
              'Lng: ${areaInfo.location.longitude.toStringAsFixed(6)}',
              style: const TextStyle(fontSize: 12, fontFamily: 'monospace'),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                  // Show full area info panel with properties
                  final landProvider = Provider.of<LandProvider>(context, listen: false);
                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (context) => AreaInfoPanel(
                      latitude: areaInfo.location.latitude,
                      longitude: areaInfo.location.longitude,
                      properties: widget.propertyProvider.properties,
                      lands: landProvider.lands,
                      areaDetails: details,
                    ),
                  );
                },
                icon: const Icon(Icons.info_outline),
                label: const Text('View Area Details & Properties'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.grey[600]),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: 'Search area (e.g., "Connaught Place, Delhi")',
          prefixIcon: _isSearching
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: Padding(
                    padding: EdgeInsets.all(12),
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                )
              : const Icon(Icons.search),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    widget.mapProvider.clearHighlightedArea();
                  },
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 16,
          ),
        ),
        onSubmitted: _performSearch,
        textInputAction: TextInputAction.search,
      ),
    );
  }
}

