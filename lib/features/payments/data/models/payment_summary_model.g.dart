// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'payment_summary_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PaymentSummaryModel _$PaymentSummaryModelFromJson(Map<String, dynamic> json) =>
    PaymentSummaryModel(
      totalCollected: (json['total_collected'] as num?)?.toDouble(),
      totalExpected: (json['total_expected'] as num?)?.toDouble(),
      collectionRate: (json['collection_rate'] as num?)?.toDouble(),
      paymentsOnTime: (json['payments_on_time'] as num?)?.toInt(),
      paymentsLate: (json['payments_late'] as num?)?.toInt(),
      paymentsMissed: (json['payments_missed'] as num?)?.toInt(),
      totalOverdueAmount: (json['total_overdue_amount'] as num?)?.toDouble(),
    );

Map<String, dynamic> _$PaymentSummaryModelToJson(
  PaymentSummaryModel instance,
) => <String, dynamic>{
  'total_collected': instance.totalCollected,
  'total_expected': instance.totalExpected,
  'collection_rate': instance.collectionRate,
  'payments_on_time': instance.paymentsOnTime,
  'payments_late': instance.paymentsLate,
  'payments_missed': instance.paymentsMissed,
  'total_overdue_amount': instance.totalOverdueAmount,
};
