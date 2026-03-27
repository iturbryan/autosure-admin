// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'approval_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ApprovalModel _$ApprovalModelFromJson(Map<String, dynamic> json) =>
    ApprovalModel(
      id: json['id'] as String?,
      applicationId: json['application_id'] as String?,
      customerName: json['customer_name'] as String?,
      customerId: json['customer_id'] as String?,
      vehicleDescription: json['vehicle_description'] as String?,
      vehiclePrice: (json['vehicle_price'] as num?)?.toDouble(),
      loanAmount: (json['loan_amount'] as num?)?.toDouble(),
      riskScore: (json['risk_score'] as num?)?.toDouble(),
      riskDecision: json['risk_decision'] as String?,
      status: json['status'] as String?,
      decision: json['decision'] as String?,
      decisionReason: json['decision_reason'] as String?,
      decidedBy: json['decided_by'] as String?,
      decidedAt: json['decided_at'] as String?,
      createdAt: json['created_at'] as String?,
    );

Map<String, dynamic> _$ApprovalModelToJson(ApprovalModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'application_id': instance.applicationId,
      'customer_name': instance.customerName,
      'customer_id': instance.customerId,
      'vehicle_description': instance.vehicleDescription,
      'vehicle_price': instance.vehiclePrice,
      'loan_amount': instance.loanAmount,
      'risk_score': instance.riskScore,
      'risk_decision': instance.riskDecision,
      'status': instance.status,
      'decision': instance.decision,
      'decision_reason': instance.decisionReason,
      'decided_by': instance.decidedBy,
      'decided_at': instance.decidedAt,
      'created_at': instance.createdAt,
    };
