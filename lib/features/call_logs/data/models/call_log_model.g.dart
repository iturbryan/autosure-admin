// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'call_log_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CallLogCustomerModel _$CallLogCustomerModelFromJson(
  Map<String, dynamic> json,
) => CallLogCustomerModel(
  id: json['id'] as String?,
  firstName: json['first_name'] as String?,
  middleName: json['middle_name'] as String?,
  lastName: json['last_name'] as String?,
  phoneNumber: json['phone_number'] as String?,
  email: json['email'] as String?,
);

Map<String, dynamic> _$CallLogCustomerModelToJson(
  CallLogCustomerModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'first_name': instance.firstName,
  'middle_name': instance.middleName,
  'last_name': instance.lastName,
  'phone_number': instance.phoneNumber,
  'email': instance.email,
};

CallLogAgentModel _$CallLogAgentModelFromJson(Map<String, dynamic> json) =>
    CallLogAgentModel(
      id: json['id'] as String?,
      email: json['email'] as String?,
      displayName: json['display_name'] as String?,
      role: json['role'] as String?,
      enabled: json['enabled'] as bool?,
      branchId: json['branch_id'] as String?,
    );

Map<String, dynamic> _$CallLogAgentModelToJson(CallLogAgentModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'email': instance.email,
      'display_name': instance.displayName,
      'role': instance.role,
      'enabled': instance.enabled,
      'branch_id': instance.branchId,
    };

CallLogModel _$CallLogModelFromJson(Map<String, dynamic> json) => CallLogModel(
  id: json['id'] as String?,
  loanId: json['loan_id'] as String?,
  loanNumber: json['loan_number'] as String?,
  agentId: json['agent_id'] as String?,
  agent:
      json['agent'] == null
          ? null
          : CallLogAgentModel.fromJson(json['agent'] as Map<String, dynamic>),
  customerId: json['customer_id'] as String?,
  customer:
      json['customer'] == null
          ? null
          : CallLogCustomerModel.fromJson(
            json['customer'] as Map<String, dynamic>,
          ),
  callDate: json['call_date'] as String?,
  callTime: json['call_time'] as String?,
  durationSeconds: (json['duration_seconds'] as num?)?.toInt(),
  feedback: json['feedback'] as String?,
  outcome: json['outcome'] as String?,
  phoneNumber: json['phoneNumber'] as String?,
  createdAt: json['created_at'] as String?,
  updatedAt: json['updated_at'] as String?,
);

Map<String, dynamic> _$CallLogModelToJson(CallLogModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'loan_id': instance.loanId,
      'loan_number': instance.loanNumber,
      'agent_id': instance.agentId,
      'agent': instance.agent,
      'customer_id': instance.customerId,
      'customer': instance.customer,
      'call_date': instance.callDate,
      'call_time': instance.callTime,
      'duration_seconds': instance.durationSeconds,
      'feedback': instance.feedback,
      'outcome': instance.outcome,
      'phoneNumber': instance.phoneNumber,
      'created_at': instance.createdAt,
      'updated_at': instance.updatedAt,
    };
