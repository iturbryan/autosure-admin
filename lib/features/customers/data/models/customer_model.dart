import 'package:json_annotation/json_annotation.dart';

part 'customer_model.g.dart';

@JsonSerializable()
class CustomerModel {
  final String? id;
  @JsonKey(name: 'first_name')
  final String? firstName;
  @JsonKey(name: 'middle_name')
  final String? middleName;
  @JsonKey(name: 'last_name')
  final String? lastName;
  final String? email;
  @JsonKey(name: 'phone_number')
  final String? phoneNumber;
  @JsonKey(name: 'national_id')
  final String? nationalId;
  @JsonKey(name: 'kra_pin')
  final String? kraPin;
  final String? role;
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

  CustomerModel({
    this.id,
    this.firstName,
    this.middleName,
    this.lastName,
    this.email,
    this.phoneNumber,
    this.nationalId,
    this.kraPin,
    this.role,
    this.phoneVerified,
    this.emailVerified,
    this.kraVerified,
    this.kycStatus,
    this.createdAt,
  });

  String get fullName => [firstName, middleName, lastName]
      .where((e) => e != null && e.isNotEmpty)
      .join(' ');

  DateTime? get createdDate =>
      createdAt != null ? DateTime.tryParse(createdAt!) : null;

  bool get isFullyVerified =>
      (phoneVerified ?? false) && (emailVerified ?? false) && (kraVerified ?? false);

  factory CustomerModel.fromJson(Map<String, dynamic> json) =>
      _$CustomerModelFromJson(json);
  Map<String, dynamic> toJson() => _$CustomerModelToJson(this);
}

