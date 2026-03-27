// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserModel _$UserModelFromJson(Map<String, dynamic> json) => UserModel(
  id: json['id'] as String?,
  email: json['email'] as String?,
  displayName: json['display_name'] as String?,
  role: json['role'] as String?,
  enabled: json['enabled'] as bool?,
  customerId: json['customer_id'] as String?,
  branchId: json['branch_id'] as String?,
);

Map<String, dynamic> _$UserModelToJson(UserModel instance) => <String, dynamic>{
  'id': instance.id,
  'email': instance.email,
  'display_name': instance.displayName,
  'role': instance.role,
  'enabled': instance.enabled,
  'customer_id': instance.customerId,
  'branch_id': instance.branchId,
};
