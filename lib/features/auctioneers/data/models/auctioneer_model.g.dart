// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auctioneer_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AuctioneerUserModel _$AuctioneerUserModelFromJson(Map<String, dynamic> json) =>
    AuctioneerUserModel(
      id: json['id'] as String?,
      email: json['email'] as String?,
      displayName: json['display_name'] as String?,
      role: json['role'] as String?,
      enabled: json['enabled'] as bool?,
      branchId: json['branch_id'] as String?,
    );

Map<String, dynamic> _$AuctioneerUserModelToJson(
  AuctioneerUserModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'email': instance.email,
  'display_name': instance.displayName,
  'role': instance.role,
  'enabled': instance.enabled,
  'branch_id': instance.branchId,
};

AuctioneerModel _$AuctioneerModelFromJson(Map<String, dynamic> json) =>
    AuctioneerModel(
      id: json['id'] as String?,
      firstName: json['first_name'] as String?,
      lastName: json['last_name'] as String?,
      email: json['email'] as String?,
      phoneNumber: json['phone_number'] as String?,
      companyName: json['company_name'] as String?,
      licenseNumber: json['license_number'] as String?,
      address: json['address'] as String?,
      active: json['active'] as bool?,
      userId: json['user_id'] as String?,
      user:
          json['user'] == null
              ? null
              : AuctioneerUserModel.fromJson(
                json['user'] as Map<String, dynamic>,
              ),
      createdAt: json['created_at'] as String?,
      updatedAt: json['updated_at'] as String?,
    );

Map<String, dynamic> _$AuctioneerModelToJson(AuctioneerModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'first_name': instance.firstName,
      'last_name': instance.lastName,
      'email': instance.email,
      'phone_number': instance.phoneNumber,
      'company_name': instance.companyName,
      'license_number': instance.licenseNumber,
      'address': instance.address,
      'active': instance.active,
      'user_id': instance.userId,
      'user': instance.user,
      'created_at': instance.createdAt,
      'updated_at': instance.updatedAt,
    };
