import 'package:json_annotation/json_annotation.dart';

part 'notification_model.g.dart';

@JsonSerializable()
class NotificationModel {
  final String? id;
  @JsonKey(name: 'user_id')
  final String? userId;
  final String? title;
  final String? message;
  final String? type;
  final String? channel;
  final String? status;
  @JsonKey(name: 'read')
  final bool? isRead;
  @JsonKey(name: 'created_at')
  final String? createdAt;

  NotificationModel({
    this.id,
    this.userId,
    this.title,
    this.message,
    this.type,
    this.channel,
    this.status,
    this.isRead,
    this.createdAt,
  });

  DateTime? get createdDate =>
      createdAt != null ? DateTime.tryParse(createdAt!) : null;

  factory NotificationModel.fromJson(Map<String, dynamic> json) =>
      _$NotificationModelFromJson(json);
  Map<String, dynamic> toJson() => _$NotificationModelToJson(this);
}

