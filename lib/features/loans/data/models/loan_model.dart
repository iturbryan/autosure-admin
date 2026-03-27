import 'package:json_annotation/json_annotation.dart';
import '../../../customers/data/models/customer_model.dart';

part 'loan_model.g.dart';

@JsonSerializable()
class LoanApplicationModel {
  final String? id;
  @JsonKey(name: 'application_number')
  final String? applicationNumber;
  @JsonKey(name: 'customer_id')
  final String? customerId;
  @JsonKey(name: 'vehicle_id')
  final String? vehicleId;
  @JsonKey(name: 'vehicle_price')
  final double? vehiclePrice;
  @JsonKey(name: 'deposit_amount')
  final double? depositAmount;
  @JsonKey(name: 'repayment_period_months')
  final int? repaymentPeriodMonths;
  final String? employer;
  @JsonKey(name: 'monthly_income')
  final double? monthlyIncome;
  @JsonKey(name: 'employment_type')
  final String? employmentType;
  final String? status;
  @JsonKey(name: 'risk_score')
  final double? riskScore;
  @JsonKey(name: 'risk_level')
  final String? riskLevel;
  @JsonKey(name: 'fraud_score')
  final double? fraudScore;
  @JsonKey(name: 'decision_reason')
  final String? decisionReason;
  @JsonKey(name: 'decided_by')
  final String? decidedBy;
  @JsonKey(name: 'decided_at')
  final String? decidedAt;
  @JsonKey(name: 'created_at')
  final String? createdAt;
  @JsonKey(name: 'updated_at')
  final String? updatedAt;

  LoanApplicationModel({
    this.id,
    this.applicationNumber,
    this.customerId,
    this.vehicleId,
    this.vehiclePrice,
    this.depositAmount,
    this.repaymentPeriodMonths,
    this.employer,
    this.monthlyIncome,
    this.employmentType,
    this.status,
    this.riskScore,
    this.riskLevel,
    this.fraudScore,
    this.decisionReason,
    this.decidedBy,
    this.decidedAt,
    this.createdAt,
    this.updatedAt,
  });

  factory LoanApplicationModel.fromJson(Map<String, dynamic> json) =>
      _$LoanApplicationModelFromJson(json);
  Map<String, dynamic> toJson() => _$LoanApplicationModelToJson(this);
}

@JsonSerializable()
class LoanModel {
  final String? id;
  @JsonKey(name: 'application_id')
  final String? applicationId;
  final LoanApplicationModel? application;
  @JsonKey(name: 'customer_id')
  final String? customerId;
  final CustomerModel? customer;
  // Legacy flat fields (kept for backward compatibility)
  @JsonKey(name: 'customer_name')
  final String? customerName;
  @JsonKey(name: 'customer_phone')
  final String? customerPhone;
  @JsonKey(name: 'loan_number')
  final String? loanNumber;
  @JsonKey(name: 'vehicle_id')
  final String? vehicleId;
  @JsonKey(name: 'vehicle_registration')
  final String? vehicleRegistration;
  @JsonKey(name: 'vehicle_description')
  final String? vehicleDescription;
  @JsonKey(name: 'principal_amount')
  final double? principalAmount;
  // Legacy field alias
  @JsonKey(name: 'loan_amount')
  final double? loanAmount;
  @JsonKey(name: 'interest_rate')
  final double? interestRate;
  @JsonKey(name: 'monthly_installment')
  final double? monthlyInstallment;
  @JsonKey(name: 'total_payable')
  final double? totalPayable;
  @JsonKey(name: 'total_paid')
  final double? totalPaid;
  @JsonKey(name: 'outstanding_balance')
  final double? outstandingBalance;
  // Legacy field alias
  @JsonKey(name: 'balance_remaining')
  final double? balanceRemaining;
  @JsonKey(name: 'repayment_period_months')
  final int? repaymentPeriodMonths;
  @JsonKey(name: 'months_paid')
  final int? monthsPaid;
  final String? status;
  @JsonKey(name: 'next_payment_date')
  final String? nextPaymentDate;
  @JsonKey(name: 'disbursement_date')
  final String? disbursementDate;
  @JsonKey(name: 'maturity_date')
  final String? maturityDate;
  // Legacy field aliases
  @JsonKey(name: 'start_date')
  final String? startDate;
  @JsonKey(name: 'end_date')
  final String? endDate;
  @JsonKey(name: 'interest_calculation_method')
  final String? interestCalculationMethod;
  @JsonKey(name: 'missed_payments')
  final int? missedPayments;
  @JsonKey(name: 'late_payments')
  final int? latePayments;
  final List<PaymentModel>? payments;
  @JsonKey(name: 'created_at')
  final String? createdAt;
  @JsonKey(name: 'updated_at')
  final String? updatedAt;

  LoanModel({
    this.id,
    this.applicationId,
    this.application,
    this.customerId,
    this.customer,
    this.customerName,
    this.customerPhone,
    this.loanNumber,
    this.vehicleId,
    this.vehicleRegistration,
    this.vehicleDescription,
    this.principalAmount,
    this.loanAmount,
    this.interestRate,
    this.monthlyInstallment,
    this.totalPayable,
    this.totalPaid,
    this.outstandingBalance,
    this.balanceRemaining,
    this.repaymentPeriodMonths,
    this.monthsPaid,
    this.status,
    this.nextPaymentDate,
    this.disbursementDate,
    this.maturityDate,
    this.startDate,
    this.endDate,
    this.interestCalculationMethod,
    this.missedPayments,
    this.latePayments,
    this.payments,
    this.createdAt,
    this.updatedAt,
  });

  /// Returns customer full name from nested customer or legacy flat field
  String get effectiveCustomerName =>
      customer?.fullName.isNotEmpty == true ? customer!.fullName : (customerName ?? '');

  /// Returns customer phone from nested customer or legacy flat field
  String? get effectiveCustomerPhone => customer?.phoneNumber ?? customerPhone;

  /// Returns customer email from nested customer
  String? get effectiveCustomerEmail => customer?.email;

  /// Returns effective application number
  String? get effectiveApplicationNumber => application?.applicationNumber;

  /// Returns effective employer from application
  String? get effectiveEmployer => application?.employer;

  /// Returns effective monthly income from application
  double? get effectiveMonthlyIncome => application?.monthlyIncome;

  /// Returns effective employment type from application
  String? get effectiveEmploymentType => application?.employmentType;

  /// Returns effective vehicle price from application
  double? get effectiveVehiclePrice => application?.vehiclePrice;

  /// Returns effective deposit amount from application
  double? get effectiveDepositAmount => application?.depositAmount;

  /// Returns effective risk score from application
  double? get effectiveRiskScore => application?.riskScore;

  /// Returns effective risk level from application
  String? get effectiveRiskLevel => application?.riskLevel;

  /// Returns effective fraud score from application
  double? get effectiveFraudScore => application?.fraudScore;

  /// Returns effective loan/principal amount
  double? get effectiveLoanAmount => principalAmount ?? loanAmount;

  /// Returns effective outstanding balance
  double? get effectiveBalance => outstandingBalance ?? balanceRemaining;

  /// Returns effective start date
  String? get effectiveStartDate => disbursementDate ?? startDate;

  /// Returns effective end date
  String? get effectiveEndDate => maturityDate ?? endDate;

  double get progressPercent {
    if (totalPayable == null || totalPayable == 0) return 0;
    return ((totalPaid ?? 0) / totalPayable!).clamp(0.0, 1.0);
  }

  bool get isInDefault => (missedPayments ?? 0) >= 3 || status == 'DEFAULTED';
  bool get hasLatePayments => (latePayments ?? 0) > 0 || (missedPayments ?? 0) > 0;

  /// Compute months paid from embedded payments if not provided
  int get effectiveMonthsPaid {
    if (monthsPaid != null) return monthsPaid!;
    if (payments != null) {
      return payments!.where((p) => p.status?.toUpperCase() == 'PAID').length;
    }
    return 0;
  }

  DateTime? get nextPaymentDateTime =>
      nextPaymentDate != null ? DateTime.tryParse(nextPaymentDate!) : null;

  DateTime? get disbursementDateTime =>
      disbursementDate != null ? DateTime.tryParse(disbursementDate!) : null;

  DateTime? get maturityDateTime =>
      maturityDate != null ? DateTime.tryParse(maturityDate!) : null;

  DateTime? get createdDateTime =>
      createdAt != null ? DateTime.tryParse(createdAt!) : null;

  factory LoanModel.fromJson(Map<String, dynamic> json) => _$LoanModelFromJson(json);
  Map<String, dynamic> toJson() => _$LoanModelToJson(this);
}

@JsonSerializable()
class PaymentModel {
  final String? id;
  @JsonKey(name: 'loan_id')
  final String? loanId;
  @JsonKey(name: 'installment_number')
  final int? installmentNumber;
  @JsonKey(name: 'payment_date')
  final String? paymentDate;
  @JsonKey(name: 'due_date')
  final String? dueDate;
  @JsonKey(name: 'amount_due')
  final double? amountDue;
  @JsonKey(name: 'amount_paid')
  final double? amountPaid;
  @JsonKey(name: 'principal_component')
  final double? principalComponent;
  @JsonKey(name: 'interest_component')
  final double? interestComponent;
  final String? status;
  @JsonKey(name: 'payment_method')
  final String? paymentMethod;
  @JsonKey(name: 'transaction_ref')
  final String? transactionRef;
  @JsonKey(name: 'is_late')
  final bool? isLate;
  @JsonKey(name: 'days_overdue')
  final int? daysOverdue;
  @JsonKey(name: 'created_at')
  final String? createdAt;

  PaymentModel({
    this.id,
    this.loanId,
    this.installmentNumber,
    this.paymentDate,
    this.dueDate,
    this.amountDue,
    this.amountPaid,
    this.principalComponent,
    this.interestComponent,
    this.status,
    this.paymentMethod,
    this.transactionRef,
    this.isLate,
    this.daysOverdue,
    this.createdAt,
  });

  DateTime? get paymentDateTime =>
      paymentDate != null ? DateTime.tryParse(paymentDate!) : null;
  DateTime? get dueDateTime =>
      dueDate != null ? DateTime.tryParse(dueDate!) : null;

  factory PaymentModel.fromJson(Map<String, dynamic> json) => _$PaymentModelFromJson(json);
  Map<String, dynamic> toJson() => _$PaymentModelToJson(this);
}
