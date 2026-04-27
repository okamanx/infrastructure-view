import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/land_model.dart';
import '../models/project_model.dart';
import '../services/project_service.dart';
import '../widgets/infrastructure_meter.dart';
import '../providers/land_provider.dart';
import 'investment_screen.dart';

class LandDetailScreen extends StatefulWidget {
  final LandModel land;

  const LandDetailScreen({
    super.key,
    required this.land,
  });

  @override
  State<LandDetailScreen> createState() => _LandDetailScreenState();
}

class _LandDetailScreenState extends State<LandDetailScreen> {
  ProjectModel? _project;
  bool _isLoadingProject = true;

  @override
  void initState() {
    super.initState();
    _loadProject();
  }

  Future<void> _loadProject() async {
    if (widget.land.status == LandStatus.investment) {
      final projectService = ProjectService();
      final project = await projectService.fetchProjectByLandId(widget.land.id);
      setState(() {
        _project = project;
        _isLoadingProject = false;
      });
    } else {
      setState(() {
        _isLoadingProject = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(symbol: '₹', decimalDigits: 0);
    final areaFormat = NumberFormat('#,###');

    return Scaffold(
      appBar: AppBar(
        title: Text('Parcel ${widget.land.parcelId}'),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status Badge
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Color(LandProvider.getStatusColor(widget.land.status))
                          .withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: Color(LandProvider.getStatusColor(widget.land.status)),
                        width: 2,
                      ),
                    ),
                    child: Text(
                      '${widget.land.status.emoji} ${widget.land.status.displayName}',
                      style: TextStyle(
                        color: Color(LandProvider.getStatusColor(widget.land.status)),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Price
            if (widget.land.price != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Price',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                      ),
                    ),
                    Text(
                      currencyFormat.format(widget.land.price),
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${currencyFormat.format((widget.land.price! / widget.land.areaSqm).round())} per sqm',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 24),

            // Infrastructure Score
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: InfrastructureMeter(land: widget.land),
            ),

            const SizedBox(height: 24),

            // Land Details
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Land Details',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildDetailRow('Area', '${areaFormat.format(widget.land.areaSqm)} sqm'),
                  if (widget.land.ownerName != null && widget.land.isPublic)
                    _buildDetailRow('Owner', widget.land.ownerName!),
                  if (widget.land.ownerContact != null && widget.land.isPublic)
                    _buildDetailRow('Contact', widget.land.ownerContact!),
                  _buildDetailRow(
                    'Parcel ID',
                    widget.land.parcelId,
                  ),
                ],
              ),
            ),

            // Project/Investment Section
            if (widget.land.status == LandStatus.investment) ...[
              const Divider(),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Investment Project',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (_isLoadingProject)
                      const Center(child: CircularProgressIndicator())
                    else if (_project != null)
                      _buildProjectInfo(_project!, currencyFormat)
                    else
                      const Text('No project found'),
                  ],
                ),
              ),
            ],

            // Action Buttons
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  if (widget.land.status == LandStatus.available)
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          // TODO: Contact seller
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Contact feature coming soon'),
                            ),
                          );
                        },
                        icon: const Icon(Icons.phone),
                        label: const Text('Contact Seller'),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                      ),
                    ),
                  if (widget.land.status == LandStatus.investment && _project != null)
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => InvestmentScreen(
                                project: _project!,
                                land: widget.land,
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Icons.trending_up),
                        label: const Text('Invest Now'),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          backgroundColor: Colors.blue,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 16,
              color: Colors.grey,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProjectInfo(ProjectModel project, NumberFormat currencyFormat) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          project.name,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        if (project.description != null) ...[
          const SizedBox(height: 8),
          Text(project.description!),
        ],
        const SizedBox(height: 16),
        _buildDetailRow(
          'Total Value',
          currencyFormat.format(project.totalProjectValue),
        ),
        _buildDetailRow(
          'Min Investment',
          currencyFormat.format(project.minimumInvestment),
        ),
        _buildDetailRow(
          'Expected ROI',
          '${project.roiExpectedPercent.toStringAsFixed(1)}%',
        ),
        _buildDetailRow(
          'Duration',
          '${project.durationMonths} months',
        ),
        _buildDetailRow(
          'Progress',
          '${project.completionPercent}%',
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: project.completionPercent / 100,
          minHeight: 8,
        ),
      ],
    );
  }
}

