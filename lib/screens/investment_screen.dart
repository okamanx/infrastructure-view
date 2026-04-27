import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/land_model.dart';
import '../models/project_model.dart';
import '../services/project_service.dart';

class InvestmentScreen extends StatefulWidget {
  final ProjectModel project;
  final LandModel land;

  const InvestmentScreen({
    super.key,
    required this.project,
    required this.land,
  });

  @override
  State<InvestmentScreen> createState() => _InvestmentScreenState();
}

class _InvestmentScreenState extends State<InvestmentScreen> {
  final _amountController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isInvesting = false;

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _submitInvestment() async {
    if (!_formKey.currentState!.validate()) return;

    final amount = double.tryParse(_amountController.text);
    if (amount == null || amount < widget.project.minimumInvestment) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Minimum investment is ${NumberFormat.currency(symbol: '₹').format(widget.project.minimumInvestment)}',
          ),
        ),
      );
      return;
    }

    setState(() {
      _isInvesting = true;
    });

    final projectService = ProjectService();
    final success = await projectService.createInvestment(
      projectId: widget.project.id,
      amount: amount,
    );

    setState(() {
      _isInvesting = false;
    });

    if (success) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Investment successful!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Investment failed. Please try again.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(symbol: '₹', decimalDigits: 0);
    final expectedReturn = _amountController.text.isNotEmpty
        ? (double.tryParse(_amountController.text) ?? 0) *
            (widget.project.roiExpectedPercent / 100)
        : 0.0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Invest in Project'),
      ),
      body: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Project Info Card
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.project.name,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        _buildInfoRow(
                          'Expected ROI',
                          '${widget.project.roiExpectedPercent.toStringAsFixed(1)}%',
                        ),
                        _buildInfoRow(
                          'Duration',
                          '${widget.project.durationMonths} months',
                        ),
                        _buildInfoRow(
                          'Minimum Investment',
                          currencyFormat.format(widget.project.minimumInvestment),
                        ),
                        _buildInfoRow(
                          'Risk Score',
                          '${widget.project.riskScore}/100',
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // Investment Amount Input
                const Text(
                  'Investment Amount',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _amountController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    prefixText: '₹ ',
                    hintText: 'Enter amount',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter investment amount';
                    }
                    final amount = double.tryParse(value);
                    if (amount == null) {
                      return 'Please enter a valid number';
                    }
                    if (amount < widget.project.minimumInvestment) {
                      return 'Amount must be at least ${currencyFormat.format(widget.project.minimumInvestment)}';
                    }
                    return null;
                  },
                  onChanged: (_) => setState(() {}),
                ),

                const SizedBox(height: 24),

                // ROI Calculation
                if (_amountController.text.isNotEmpty)
                  Card(
                    color: Colors.blue[50],
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Projected Returns',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          _buildInfoRow(
                            'Investment',
                            currencyFormat.format(
                              double.tryParse(_amountController.text) ?? 0,
                            ),
                          ),
                          _buildInfoRow(
                            'Expected Return',
                            currencyFormat.format(expectedReturn),
                            isHighlighted: true,
                          ),
                          _buildInfoRow(
                            'Total Value',
                            currencyFormat.format(
                              (double.tryParse(_amountController.text) ?? 0) +
                                  expectedReturn,
                            ),
                            isHighlighted: true,
                          ),
                        ],
                      ),
                    ),
                  ),

                const SizedBox(height: 32),

                // Invest Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isInvesting ? null : _submitInvestment,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      backgroundColor: Colors.blue,
                    ),
                    child: _isInvesting
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : const Text(
                            'Invest Now',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),

                const SizedBox(height: 16),

                // Disclaimer
                Text(
                  '⚠️ Investments are subject to market risks. Please read all terms and conditions before investing.',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                    fontStyle: FontStyle.italic,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, {bool isHighlighted = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[700],
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: isHighlighted ? Colors.blue : null,
            ),
          ),
        ],
      ),
    );
  }
}


