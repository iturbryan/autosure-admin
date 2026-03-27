// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserModel _$UserModelFromJson(Map<String, dynamic> json) => UserModel(
  id: json['id'] as String?,
  firstName: json['first_name'] as String?,
  middleName: json['middle_name'] as String?,
  lastName: json['last_name'] as String?,
  email: json['email'] as String?,
  displayName: json['display_name'] as String?,
  phoneNumber: json['phone_number'] as String?,
  nationalId: json['national_id'] as String?,
  kraPin: json['kra_pin'] as String?,
  role: json['role'] as String?,
  enabled: json['enabled'] as bool?,
  customerId: json['customer_id'] as String?,
  branchId: json['branch_id'] as String?,
  phoneVerified: json['phone_verified'] as bool?,
  emailVerified: json['email_verified'] as bool?,
  kraVerified: json['kra_verified'] as bool?,
  kycStatus: json['kyc_status'] as String?,
  createdAt: json['created_at'] as String?,
);

Map<String, dynamic> _$UserModelToJson(UserModel instance) => <String, dynamic>{
  'id': instance.id,
  'first_name': instance.firstName,
  'middle_name': instance.middleName,
  'last_name': instance.lastName,
  'email': instance.email,
  'display_name': instance.displayName,
  'phone_number': instance.phoneNumber,
  'national_id': instance.nationalId,
  'kra_pin': instance.kraPin,
  'role': instance.role,
  'enabled': instance.enabled,
  'customer_id': instance.customerId,
  'branch_id': instance.branchId,
  'phone_verified': instance.phoneVerified,
  'email_verified': instance.emailVerified,
  'kra_verified': instance.kraVerified,
  'kyc_status': instance.kycStatus,
  'created_at': instance.createdAt,
};
