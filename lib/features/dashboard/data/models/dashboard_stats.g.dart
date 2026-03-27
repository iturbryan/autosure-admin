// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dashboard_stats.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DashboardStats _$DashboardStatsFromJson(
  Map<String, dynamic> json,
) => DashboardStats(
  totalApplicationsToday:
      (json['total_applications_today'] as num?)?.toInt() ?? 0,
  pendingApplications: (json['pending_applications'] as num?)?.toInt() ?? 0,
  approvedApplications: (json['approved_applications'] as num?)?.toInt() ?? 0,
  rejectedApplications: (json['rejected_applications'] as num?)?.toInt() ?? 0,
  activeLoans: (json['active_loans'] as num?)?.toInt() ?? 0,
  loansInDefault: (json['loans_in_default'] as num?)?.toInt() ?? 0,
  totalDisbursed: (json['total_disbursed'] as num?)?.toDouble(),
  totalCollected: (json['total_collected'] as num?)?.toDouble(),
  approvalRate: (json['approval_rate'] as num?)?.toDouble(),
  defaultRate: (json['default_rate'] as num?)?.toDouble(),
  applicationsPerDay:
      (json['applications_per_day'] as List<dynamic>?)
          ?.map((e) => ChartDataPoint.fromJson(e as Map<String, dynamic>))
          .toList(),
  repaymentRate: (json['repayment_rate'] as num?)?.toDouble(),
);

Map<String, dynamic> _$DashboardStatsToJson(DashboardStats instance) =>
    <String, dynamic>{
      'total_applications_today': instance.totalApplicationsToday,
      'pending_applications': instance.pendingApplications,
      'approved_applications': instance.approvedApplications,
      'rejected_applications': instance.rejectedApplications,
      'active_loans': instance.activeLoans,
      'loans_in_default': instance.loansInDefault,
      'total_disbursed': instance.totalDisbursed,
      'total_collected': instance.totalCollected,
      'approval_rate': instance.approvalRate,
      'default_rate': instance.defaultRate,
      'applications_per_day': instance.applicationsPerDay,
      'repayment_rate': instance.repaymentRate,
    };

ChartDataPoint _$ChartDataPointFromJson(Map<String, dynamic> json) =>
    ChartDataPoint(
      label: json['label'] as String,
      value: (json['value'] as num).toDouble(),
    );

Map<String, dynamic> _$ChartDataPointToJson(ChartDataPoint instance) =>
    <String, dynamic>{'label': instance.label, 'value': instance.value};
