// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'kyc_document_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

KycDocumentModel _$KycDocumentModelFromJson(Map<String, dynamic> json) =>
    KycDocumentModel(
      id: json['id'] as String?,
      customerId: json['customer_id'] as String?,
      documentType: json['document_type'] as String?,
      fileUrl: json['file_url'] as String?,
      fileName: json['file_name'] as String?,
      status: json['status'] as String?,
      rejectionReason: json['rejection_reason'] as String?,
      verifiedBy: json['verified_by'] as String?,
      verifiedAt: json['verified_at'] as String?,
      createdAt: json['created_at'] as String?,
    );

Map<String, dynamic> _$KycDocumentModelToJson(KycDocumentModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'customer_id': instance.customerId,
      'document_type': instance.documentType,
      'file_url': instance.fileUrl,
      'file_name': instance.fileName,
      'status': instance.status,
      'rejection_reason': instance.rejectionReason,
      'verified_by': instance.verifiedBy,
      'verified_at': instance.verifiedAt,
      'created_at': instance.createdAt,
    };

KycStatusModel _$KycStatusModelFromJson(Map<String, dynamic> json) =>
    KycStatusModel(
      customerId: json['customer_id'] as String?,
      overallStatus: json['overall_status'] as String?,
      documents:
          (json['documents'] as List<dynamic>?)
              ?.map((e) => KycDocumentModel.fromJson(e as Map<String, dynamic>))
              .toList(),
      idVerified: json['id_verified'] as bool?,
      kraVerified: json['kra_verified'] as bool?,
    );

Map<String, dynamic> _$KycStatusModelToJson(KycStatusModel instance) =>
    <String, dynamic>{
      'customer_id': instance.customerId,
      'overall_status': instance.overallStatus,
      'documents': instance.documents,
      'id_verified': instance.idVerified,
      'kra_verified': instance.kraVerified,
    };
