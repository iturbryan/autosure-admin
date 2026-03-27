import 'package:json_annotation/json_annotation.dart';

part 'approval_model.g.dart';

@JsonSerializable()
class ApprovalModel {
  final String? id;
  @JsonKey(name: 'application_id')
  final String? applicationId;
  @JsonKey(name: 'customer_name')
  final String? customerName;
  @JsonKey(name: 'customer_id')
  final String? customerId;
  @JsonKey(name: 'vehicle_description')
  final String? vehicleDescription;
  @JsonKey(name: 'vehicle_price')
  final double? vehiclePrice;
  @JsonKey(name: 'loan_amount')
  final double? loanAmount;
  @JsonKey(name: 'risk_score')
  final double? riskScore;
  @JsonKey(name: 'risk_decision')
  final String? riskDecision;
  final String? status;
  final String? decision;
  @JsonKey(name: 'decision_reason')
  final String? decisionReason;
  @JsonKey(name: 'decided_by')
  final String? decidedBy;
  @JsonKey(name: 'decided_at')
  final String? decidedAt;
  @JsonKey(name: 'created_at')
  final String? createdAt;

  ApprovalModel({
    this.id,
    this.applicationId,
    this.customerName,
    this.customerId,
    this.vehicleDescription,
    this.vehiclePrice,
    this.loanAmount,
    this.riskScore,
    this.riskDecision,
    this.status,
    this.decision,
    this.decisionReason,
    this.decidedBy,
    this.decidedAt,
    this.createdAt,
  });

  DateTime? get createdDate =>
      createdAt != null ? DateTime.tryParse(createdAt!) : null;

  DateTime? get decidedDate =>
      decidedAt != null ? DateTime.tryParse(decidedAt!) : null;

  factory ApprovalModel.fromJson(Map<String, dynamic> json) =>
      _$ApprovalModelFromJson(json);
  Map<String, dynamic> toJson() => _$ApprovalModelToJson(this);
}

