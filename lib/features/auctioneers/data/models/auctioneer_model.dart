import 'package:json_annotation/json_annotation.dart';

part 'auctioneer_model.g.dart';

@JsonSerializable()
class AuctioneerUserModel {
  final String? id;
  final String? email;
  @JsonKey(name: 'display_name')
  final String? displayName;
  final String? role;
  final bool? enabled;
  @JsonKey(name: 'branch_id')
  final String? branchId;

  AuctioneerUserModel({
    this.id,
    this.email,
    this.displayName,
    this.role,
    this.enabled,
    this.branchId,
  });

  factory AuctioneerUserModel.fromJson(Map<String, dynamic> json) =>
      _$AuctioneerUserModelFromJson(json);
  Map<String, dynamic> toJson() => _$AuctioneerUserModelToJson(this);
}

@JsonSerializable()
class AuctioneerModel {
  final String? id;
  @JsonKey(name: 'first_name')
  final String? firstName;
  @JsonKey(name: 'last_name')
  final String? lastName;
  final String? email;
  @JsonKey(name: 'phone_number')
  final String? phoneNumber;
  @JsonKey(name: 'company_name')
  final String? companyName;
  @JsonKey(name: 'license_number')
  final String? licenseNumber;
  final String? address;
  final bool? active;
  @JsonKey(name: 'user_id')
  final String? userId;
  final AuctioneerUserModel? user;
  @JsonKey(name: 'created_at')
  final String? createdAt;
  @JsonKey(name: 'updated_at')
  final String? updatedAt;

  AuctioneerModel({
    this.id,
    this.firstName,
    this.lastName,
    this.email,
    this.phoneNumber,
    this.companyName,
    this.licenseNumber,
    this.address,
    this.active,
    this.userId,
    this.user,
    this.createdAt,
    this.updatedAt,
  });

  String get fullName {
    final parts = [firstName, lastName]
        .where((p) => p != null && p.isNotEmpty)
        .toList();
    return parts.isNotEmpty ? parts.join(' ') : 'Unnamed';
  }

  String get initials {
    final f = firstName?.isNotEmpty == true ? firstName![0] : '';
    final l = lastName?.isNotEmpty == true ? lastName![0] : '';
    if (f.isEmpty && l.isEmpty) return '?';
    return '$f$l'.toUpperCase();
  }

  bool get isActive => active ?? true;

  String get statusLabel => isActive ? 'ACTIVE' : 'INACTIVE';

  DateTime? get createdDate =>
      createdAt != null ? DateTime.tryParse(createdAt!) : null;

  DateTime? get updatedDate =>
      updatedAt != null ? DateTime.tryParse(updatedAt!) : null;

  factory AuctioneerModel.fromJson(Map<String, dynamic> json) =>
      _$AuctioneerModelFromJson(json);
  Map<String, dynamic> toJson() => _$AuctioneerModelToJson(this);
}
