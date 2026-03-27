import 'package:json_annotation/json_annotation.dart';

part 'user_model.g.dart';

@JsonSerializable()
class UserModel {
  final String? id;
  @JsonKey(name: 'first_name')
  final String? firstName;
  @JsonKey(name: 'middle_name')
  final String? middleName;
  @JsonKey(name: 'last_name')
  final String? lastName;
  final String? email;
  @JsonKey(name: 'display_name')
  final String? displayName;
  @JsonKey(name: 'phone_number')
  final String? phoneNumber;
  @JsonKey(name: 'national_id')
  final String? nationalId;
  @JsonKey(name: 'kra_pin')
  final String? kraPin;
  final String? role;
  final bool? enabled;
  @JsonKey(name: 'customer_id')
  final String? customerId;
  @JsonKey(name: 'branch_id')
  final String? branchId;
  @JsonKey(name: 'phone_verified')
  final bool? phoneVerified;
  @JsonKey(name: 'email_verified')
  final bool? emailVerified;
  @JsonKey(name: 'kra_verified')
  final bool? kraVerified;
  @JsonKey(name: 'kyc_status')
  final String? kycStatus;
  @JsonKey(name: 'created_at')
  final String? createdAt;

  UserModel({
    this.id,
    this.firstName,
    this.middleName,
    this.lastName,
    this.email,
    this.displayName,
    this.phoneNumber,
    this.nationalId,
    this.kraPin,
    this.role,
    this.enabled,
    this.customerId,
    this.branchId,
    this.phoneVerified,
    this.emailVerified,
    this.kraVerified,
    this.kycStatus,
    this.createdAt,
  });

  String get fullName =>
      displayName ??
      [firstName, middleName, lastName]
          .where((e) => e != null && e.isNotEmpty)
          .join(' ');

  bool get isActive => enabled ?? true;

  factory UserModel.fromJson(Map<String, dynamic> json) => _$UserModelFromJson(json);
  Map<String, dynamic> toJson() => _$UserModelToJson(this);
}
