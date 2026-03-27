import 'package:json_annotation/json_annotation.dart';

part 'audit_log_model.g.dart';

@JsonSerializable()
class AuditLogModel {
  final String? id;
  @JsonKey(name: 'event_type')
  final String? eventType;
  @JsonKey(name: 'actor_id')
  final String? actorId;
  @JsonKey(name: 'actor_name')
  final String? actorName;
  @JsonKey(name: 'actor_role')
  final String? actorRole;
  @JsonKey(name: 'entity_type')
  final String? entityType;
  @JsonKey(name: 'entity_id')
  final String? entityId;
  final String? description;
  @JsonKey(name: 'ip_address')
  final String? ipAddress;
  final Map<String, dynamic>? metadata;
  @JsonKey(name: 'created_at')
  final String? createdAt;

  AuditLogModel({
    this.id,
    this.eventType,
    this.actorId,
    this.actorName,
    this.actorRole,
    this.entityType,
    this.entityId,
    this.description,
    this.ipAddress,
    this.metadata,
    this.createdAt,
  });

  DateTime? get createdDate =>
      createdAt != null ? DateTime.tryParse(createdAt!) : null;

  factory AuditLogModel.fromJson(Map<String, dynamic> json) =>
      _$AuditLogModelFromJson(json);
  Map<String, dynamic> toJson() => _$AuditLogModelToJson(this);
}

