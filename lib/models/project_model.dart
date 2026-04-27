import 'package:equatable/equatable.dart';

enum ProjectStatus {
  planning,
  inProgress,
  completed,
  cancelled,
}

class ProjectModel extends Equatable {
  final String id;
  final String landId;
  final String name;
  final String? description;
  final ProjectStatus status;
  
  // Investment Details
  final double totalProjectValue;
  final double minimumInvestment;
  final double currentInvestment;
  final double roiExpectedPercent;
  final int durationMonths;
  
  // Risk & Progress
  final int riskScore; // 0-100
  final int completionPercent; // 0-100
  
  // Timeline
  final DateTime? startDate;
  final DateTime? expectedCompletionDate;
  final DateTime? actualCompletionDate;
  
  final DateTime createdAt;
  final DateTime updatedAt;

  const ProjectModel({
    required this.id,
    required this.landId,
    required this.name,
    this.description,
    required this.status,
    required this.totalProjectValue,
    required this.minimumInvestment,
    this.currentInvestment = 0,
    required this.roiExpectedPercent,
    required this.durationMonths,
    this.riskScore = 50,
    this.completionPercent = 0,
    this.startDate,
    this.expectedCompletionDate,
    this.actualCompletionDate,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ProjectModel.fromJson(Map<String, dynamic> json) {
    return ProjectModel(
      id: json['id'] as String,
      landId: json['land_id'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      status: _parseStatus(json['status'] as String),
      totalProjectValue: (json['total_project_value'] as num).toDouble(),
      minimumInvestment: (json['minimum_investment'] as num).toDouble(),
      currentInvestment: (json['current_investment'] as num? ?? 0).toDouble(),
      roiExpectedPercent: (json['roi_expected_percent'] as num).toDouble(),
      durationMonths: json['duration_months'] as int,
      riskScore: json['risk_score'] as int? ?? 50,
      completionPercent: json['completion_percent'] as int? ?? 0,
      startDate: json['start_date'] != null 
          ? DateTime.parse(json['start_date'] as String)
          : null,
      expectedCompletionDate: json['expected_completion_date'] != null
          ? DateTime.parse(json['expected_completion_date'] as String)
          : null,
      actualCompletionDate: json['actual_completion_date'] != null
          ? DateTime.parse(json['actual_completion_date'] as String)
          : null,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  static ProjectStatus _parseStatus(String status) {
    switch (status) {
      case 'planning':
        return ProjectStatus.planning;
      case 'in_progress':
        return ProjectStatus.inProgress;
      case 'completed':
        return ProjectStatus.completed;
      case 'cancelled':
        return ProjectStatus.cancelled;
      default:
        return ProjectStatus.planning;
    }
  }

  // Calculate expected return for an investment amount
  double calculateExpectedReturn(double investmentAmount) {
    return investmentAmount * (roiExpectedPercent / 100);
  }

  // Calculate ROI percentage
  double calculateROI(double investmentAmount, double returnAmount) {
    if (investmentAmount == 0) return 0;
    return ((returnAmount - investmentAmount) / investmentAmount) * 100;
  }

  // Get investment progress percentage
  double get investmentProgressPercent {
    if (totalProjectValue == 0) return 0;
    return (currentInvestment / totalProjectValue) * 100;
  }

  @override
  List<Object?> get props => [
        id,
        landId,
        name,
        status,
        totalProjectValue,
        minimumInvestment,
        roiExpectedPercent,
      ];
}


