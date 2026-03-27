import 'package:json_annotation/json_annotation.dart';

part 'kyc_document_model.g.dart';

@JsonSerializable()
class KycDocumentModel {
  final String? id;
  @JsonKey(name: 'customer_id')
  final String? customerId;
  @JsonKey(name: 'document_type')
  final String? documentType;
  @JsonKey(name: 'file_url')
  final String? fileUrl;
  @JsonKey(name: 'file_name')
  final String? fileName;
  final String? status;
  @JsonKey(name: 'rejection_reason')
  final String? rejectionReason;
  @JsonKey(name: 'verified_by')
  final String? verifiedBy;
  @JsonKey(name: 'verified_at')
  final String? verifiedAt;
  @JsonKey(name: 'created_at')
  final String? createdAt;

  KycDocumentModel({
    this.id,
    this.customerId,
    this.documentType,
    this.fileUrl,
    this.fileName,
    this.status,
    this.rejectionReason,
    this.verifiedBy,
    this.verifiedAt,
    this.createdAt,
  });

  String get displayType {
    switch (documentType) {
      case 'ID_FRONT':
        return 'ID Card (Front)';
      case 'ID_BACK':
        return 'ID Card (Back)';
      case 'KRA_CERTIFICATE':
        return 'KRA PIN Certificate';
      case 'PASSPORT_PHOTO':
        return 'Passport Photo';
      default:
        return documentType ?? 'Unknown';
    }
  }

  factory KycDocumentModel.fromJson(Map<String, dynamic> json) =>
      _$KycDocumentModelFromJson(json);
  Map<String, dynamic> toJson() => _$KycDocumentModelToJson(this);
}

@JsonSerializable()
class KycStatusModel {
  @JsonKey(name: 'customer_id')
  final String? customerId;
  @JsonKey(name: 'overall_status')
  final String? overallStatus;
  final List<KycDocumentModel>? documents;
  @JsonKey(name: 'id_verified')
  final bool? idVerified;
  @JsonKey(name: 'kra_verified')
  final bool? kraVerified;

  KycStatusModel({
    this.customerId,
    this.overallStatus,
    this.documents,
    this.idVerified,
    this.kraVerified,
  });

  factory KycStatusModel.fromJson(Map<String, dynamic> json) =>
      _$KycStatusModelFromJson(json);
  Map<String, dynamic> toJson() => _$KycStatusModelToJson(this);
}

