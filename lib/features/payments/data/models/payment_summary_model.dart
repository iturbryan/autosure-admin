import 'package:json_annotation/json_annotation.dart';

part 'payment_summary_model.g.dart';

@JsonSerializable()
class PaymentSummaryModel {
  @JsonKey(name: 'total_collected')
  final double? totalCollected;
  @JsonKey(name: 'total_expected')
  final double? totalExpected;
  @JsonKey(name: 'collection_rate')
  final double? collectionRate;
  @JsonKey(name: 'payments_on_time')
  final int? paymentsOnTime;
  @JsonKey(name: 'payments_late')
  final int? paymentsLate;
  @JsonKey(name: 'payments_missed')
  final int? paymentsMissed;
  @JsonKey(name: 'total_overdue_amount')
  final double? totalOverdueAmount;

  PaymentSummaryModel({
    this.totalCollected,
    this.totalExpected,
    this.collectionRate,
    this.paymentsOnTime,
    this.paymentsLate,
    this.paymentsMissed,
    this.totalOverdueAmount,
  });

  factory PaymentSummaryModel.fromJson(Map<String, dynamic> json) =>
      _$PaymentSummaryModelFromJson(json);
  Map<String, dynamic> toJson() => _$PaymentSummaryModelToJson(this);
}

