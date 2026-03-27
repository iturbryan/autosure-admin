import 'package:json_annotation/json_annotation.dart';

part 'dashboard_stats.g.dart';

@JsonSerializable()
class DashboardStats {
  @JsonKey(name: 'total_applications_today')
  final int totalApplicationsToday;
  @JsonKey(name: 'pending_applications')
  final int pendingApplications;
  @JsonKey(name: 'approved_applications')
  final int approvedApplications;
  @JsonKey(name: 'rejected_applications')
  final int rejectedApplications;
  @JsonKey(name: 'active_loans')
  final int activeLoans;
  @JsonKey(name: 'loans_in_default')
  final int loansInDefault;
  @JsonKey(name: 'total_disbursed')
  final double? totalDisbursed;
  @JsonKey(name: 'total_collected')
  final double? totalCollected;
  @JsonKey(name: 'approval_rate')
  final double? approvalRate;
  @JsonKey(name: 'default_rate')
  final double? defaultRate;
  @JsonKey(name: 'applications_per_day')
  final List<ChartDataPoint>? applicationsPerDay;
  @JsonKey(name: 'repayment_rate')
  final double? repaymentRate;

  DashboardStats({
    this.totalApplicationsToday = 0,
    this.pendingApplications = 0,
    this.approvedApplications = 0,
    this.rejectedApplications = 0,
    this.activeLoans = 0,
    this.loansInDefault = 0,
    this.totalDisbursed,
    this.totalCollected,
    this.approvalRate,
    this.defaultRate,
    this.applicationsPerDay,
    this.repaymentRate,
  });

  factory DashboardStats.fromJson(Map<String, dynamic> json) =>
      _$DashboardStatsFromJson(json);
  Map<String, dynamic> toJson() => _$DashboardStatsToJson(this);

  factory DashboardStats.empty() => DashboardStats();
}

@JsonSerializable()
class ChartDataPoint {
  final String label;
  final double value;

  ChartDataPoint({required this.label, required this.value});

  factory ChartDataPoint.fromJson(Map<String, dynamic> json) =>
      _$ChartDataPointFromJson(json);
  Map<String, dynamic> toJson() => _$ChartDataPointToJson(this);
}

