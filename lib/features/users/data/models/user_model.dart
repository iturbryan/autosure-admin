import 'package:json_annotation/json_annotation.dart';

part 'user_model.g.dart';

@JsonSerializable()
class UserModel {
  final String? id;
  final String? email;
  @JsonKey(name: 'display_name')
  final String? displayName;
  final String? role;
  final bool? enabled;
  @JsonKey(name: 'customer_id')
  final String? customerId;
  @JsonKey(name: 'branch_id')
  final String? branchId;

  UserModel({
    this.id,
    this.email,
    this.displayName,
    this.role,
    this.enabled,
    this.customerId,
    this.branchId,
  });

  String get fullName => displayName ?? '';

  String get displayRole {
    return role?.replaceAll('ROLE_', '').replaceAll('_', ' ') ?? 'N/A';
  }

  String get effectiveRole => role ?? 'UNKNOWN';

  bool get isActive => enabled ?? true;

  bool get isLocked => false;

  String get statusLabel {
    if (!isActive) return 'DISABLED';
    return 'ACTIVE';
  }

  factory UserModel.fromJson(Map<String, dynamic> json) =>
      _$UserModelFromJson(json);
  Map<String, dynamic> toJson() => _$UserModelToJson(this);
}
