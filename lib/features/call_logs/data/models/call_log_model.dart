import 'package:json_annotation/json_annotation.dart';

part 'call_log_model.g.dart';

@JsonSerializable()
class CallLogCustomerModel {
  final String? id;
  @JsonKey(name: 'first_name')
  final String? firstName;
  @JsonKey(name: 'middle_name')
  final String? middleName;
  @JsonKey(name: 'last_name')
  final String? lastName;
  @JsonKey(name: 'phone_number')
  final String? phoneNumber;
  final String? email;

  CallLogCustomerModel({
    this.id,
    this.firstName,
    this.middleName,
    this.lastName,
    this.phoneNumber,
    this.email,
  });

  String get fullName {
    final parts = [firstName, middleName, lastName]
        .where((p) => p != null && p.isNotEmpty)
        .toList();
    return parts.join(' ');
  }

  factory CallLogCustomerModel.fromJson(Map<String, dynamic> json) =>
      _$CallLogCustomerModelFromJson(json);
  Map<String, dynamic> toJson() => _$CallLogCustomerModelToJson(this);
}

@JsonSerializable()
class CallLogAgentModel {
  final String? id;
  final String? email;
  @JsonKey(name: 'display_name')
  final String? displayName;
  final String? role;
  final bool? enabled;
  @JsonKey(name: 'branch_id')
  final String? branchId;

  CallLogAgentModel({
    this.id,
    this.email,
    this.displayName,
    this.role,
    this.enabled,
    this.branchId,
  });

  String get fullName => displayName ?? '';

  String get displayRole =>
      role?.replaceAll('ROLE_', '').replaceAll('_', ' ') ?? 'N/A';

  factory CallLogAgentModel.fromJson(Map<String, dynamic> json) =>
      _$CallLogAgentModelFromJson(json);
  Map<String, dynamic> toJson() => _$CallLogAgentModelToJson(this);
}

@JsonSerializable()
class CallLogModel {
  final String? id;

  // Loan info
  @JsonKey(name: 'loan_id')
  final String? loanId;
  @JsonKey(name: 'loan_number')
  final String? loanNumber;

  // Agent info
  @JsonKey(name: 'agent_id')
  final String? agentId;
  final CallLogAgentModel? agent;

  // Customer info
  @JsonKey(name: 'customer_id')
  final String? customerId;
  final CallLogCustomerModel? customer;

  // Call details
  @JsonKey(name: 'call_date')
  final String? callDate;
  @JsonKey(name: 'call_time')
  final String? callTime;
  @JsonKey(name: 'duration_seconds')
  final int? durationSeconds;
  final String? feedback;
  final String? outcome;
  final String? phoneNumber;

  // Timestamps
  @JsonKey(name: 'created_at')
  final String? createdAt;
  @JsonKey(name: 'updated_at')
  final String? updatedAt;

  CallLogModel({
    this.id,
    this.loanId,
    this.loanNumber,
    this.agentId,
    this.agent,
    this.customerId,
    this.customer,
    this.callDate,
    this.callTime,
    this.durationSeconds,
    this.feedback,
    this.outcome,
    this.phoneNumber,
    this.createdAt,
    this.updatedAt,
  });

  // ── Convenience getters ──

  /// Customer full name from nested object
  String get effectiveCustomerName =>
      customer?.fullName ?? 'Unknown Customer';

  /// Customer phone from nested object
  String get effectiveCustomerPhone =>
      customer?.phoneNumber ?? '';

  /// Agent display name from nested object
  String get effectiveAgentName =>
      agent?.fullName ?? 'Unknown Agent';

  /// Agent role label
  String get effectiveAgentRole =>
      agent?.displayRole ?? 'N/A';

  String get formattedDuration {
    if (durationSeconds == null) return 'N/A';
    final mins = durationSeconds! ~/ 60;
    final secs = durationSeconds! % 60;
    if (mins > 0) return '${mins}m ${secs}s';
    return '${secs}s';
  }

  /// Combine call_date + call_time into a DateTime
  DateTime? get calledDateTime {
    if (callDate == null) return null;
    if (callTime != null) {
      return DateTime.tryParse('${callDate}T$callTime');
    }
    return DateTime.tryParse(callDate!);
  }

  DateTime? get createdDate =>
      createdAt != null ? DateTime.tryParse(createdAt!) : null;

  factory CallLogModel.fromJson(Map<String, dynamic> json) =>
      _$CallLogModelFromJson(json);
  Map<String, dynamic> toJson() => _$CallLogModelToJson(this);
}
