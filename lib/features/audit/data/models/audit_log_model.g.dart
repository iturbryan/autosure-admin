// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'audit_log_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AuditLogModel _$AuditLogModelFromJson(Map<String, dynamic> json) =>
    AuditLogModel(
      id: json['id'] as String?,
      eventType: json['event_type'] as String?,
      actorId: json['actor_id'] as String?,
      actorName: json['actor_name'] as String?,
      actorRole: json['actor_role'] as String?,
      entityType: json['entity_type'] as String?,
      entityId: json['entity_id'] as String?,
      description: json['description'] as String?,
      ipAddress: json['ip_address'] as String?,
      metadata: json['metadata'] as Map<String, dynamic>?,
      createdAt: json['created_at'] as String?,
    );

Map<String, dynamic> _$AuditLogModelToJson(AuditLogModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'event_type': instance.eventType,
      'actor_id': instance.actorId,
      'actor_name': instance.actorName,
      'actor_role': instance.actorRole,
      'entity_type': instance.entityType,
      'entity_id': instance.entityId,
      'description': instance.description,
      'ip_address': instance.ipAddress,
      'metadata': instance.metadata,
      'created_at': instance.createdAt,
    };
