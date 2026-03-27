// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'loan_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LoanApplicationModel _$LoanApplicationModelFromJson(
  Map<String, dynamic> json,
) => LoanApplicationModel(
  id: json['id'] as String?,
  applicationNumber: json['application_number'] as String?,
  customerId: json['customer_id'] as String?,
  vehicleId: json['vehicle_id'] as String?,
  vehiclePrice: (json['vehicle_price'] as num?)?.toDouble(),
  depositAmount: (json['deposit_amount'] as num?)?.toDouble(),
  repaymentPeriodMonths: (json['repayment_period_months'] as num?)?.toInt(),
  employer: json['employer'] as String?,
  monthlyIncome: (json['monthly_income'] as num?)?.toDouble(),
  employmentType: json['employment_type'] as String?,
  status: json['status'] as String?,
  riskScore: (json['risk_score'] as num?)?.toDouble(),
  riskLevel: json['risk_level'] as String?,
  fraudScore: (json['fraud_score'] as num?)?.toDouble(),
  decisionReason: json['decision_reason'] as String?,
  decidedBy: json['decided_by'] as String?,
  decidedAt: json['decided_at'] as String?,
  createdAt: json['created_at'] as String?,
  updatedAt: json['updated_at'] as String?,
);

Map<String, dynamic> _$LoanApplicationModelToJson(
  LoanApplicationModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'application_number': instance.applicationNumber,
  'customer_id': instance.customerId,
  'vehicle_id': instance.vehicleId,
  'vehicle_price': instance.vehiclePrice,
  'deposit_amount': instance.depositAmount,
  'repayment_period_months': instance.repaymentPeriodMonths,
  'employer': instance.employer,
  'monthly_income': instance.monthlyIncome,
  'employment_type': instance.employmentType,
  'status': instance.status,
  'risk_score': instance.riskScore,
  'risk_level': instance.riskLevel,
  'fraud_score': instance.fraudScore,
  'decision_reason': instance.decisionReason,
  'decided_by': instance.decidedBy,
  'decided_at': instance.decidedAt,
  'created_at': instance.createdAt,
  'updated_at': instance.updatedAt,
};

LoanModel _$LoanModelFromJson(Map<String, dynamic> json) => LoanModel(
  id: json['id'] as String?,
  applicationId: json['application_id'] as String?,
  application:
      json['application'] == null
          ? null
          : LoanApplicationModel.fromJson(
            json['application'] as Map<String, dynamic>,
          ),
  customerId: json['customer_id'] as String?,
  customer:
      json['customer'] == null
          ? null
          : CustomerModel.fromJson(json['customer'] as Map<String, dynamic>),
  customerName: json['customer_name'] as String?,
  customerPhone: json['customer_phone'] as String?,
  loanNumber: json['loan_number'] as String?,
  vehicleId: json['vehicle_id'] as String?,
  vehicleRegistration: json['vehicle_registration'] as String?,
  vehicleDescription: json['vehicle_description'] as String?,
  principalAmount: (json['principal_amount'] as num?)?.toDouble(),
  loanAmount: (json['loan_amount'] as num?)?.toDouble(),
  interestRate: (json['interest_rate'] as num?)?.toDouble(),
  monthlyInstallment: (json['monthly_installment'] as num?)?.toDouble(),
  totalPayable: (json['total_payable'] as num?)?.toDouble(),
  totalPaid: (json['total_paid'] as num?)?.toDouble(),
  outstandingBalance: (json['outstanding_balance'] as num?)?.toDouble(),
  balanceRemaining: (json['balance_remaining'] as num?)?.toDouble(),
  repaymentPeriodMonths: (json['repayment_period_months'] as num?)?.toInt(),
  monthsPaid: (json['months_paid'] as num?)?.toInt(),
  status: json['status'] as String?,
  nextPaymentDate: json['next_payment_date'] as String?,
  disbursementDate: json['disbursement_date'] as String?,
  maturityDate: json['maturity_date'] as String?,
  startDate: json['start_date'] as String?,
  endDate: json['end_date'] as String?,
  interestCalculationMethod: json['interest_calculation_method'] as String?,
  missedPayments: (json['missed_payments'] as num?)?.toInt(),
  latePayments: (json['late_payments'] as num?)?.toInt(),
  payments:
      (json['payments'] as List<dynamic>?)
          ?.map((e) => PaymentModel.fromJson(e as Map<String, dynamic>))
          .toList(),
  createdAt: json['created_at'] as String?,
  updatedAt: json['updated_at'] as String?,
);

Map<String, dynamic> _$LoanModelToJson(LoanModel instance) => <String, dynamic>{
  'id': instance.id,
  'application_id': instance.applicationId,
  'application': instance.application,
  'customer_id': instance.customerId,
  'customer': instance.customer,
  'customer_name': instance.customerName,
  'customer_phone': instance.customerPhone,
  'loan_number': instance.loanNumber,
  'vehicle_id': instance.vehicleId,
  'vehicle_registration': instance.vehicleRegistration,
  'vehicle_description': instance.vehicleDescription,
  'principal_amount': instance.principalAmount,
  'loan_amount': instance.loanAmount,
  'interest_rate': instance.interestRate,
  'monthly_installment': instance.monthlyInstallment,
  'total_payable': instance.totalPayable,
  'total_paid': instance.totalPaid,
  'outstanding_balance': instance.outstandingBalance,
  'balance_remaining': instance.balanceRemaining,
  'repayment_period_months': instance.repaymentPeriodMonths,
  'months_paid': instance.monthsPaid,
  'status': instance.status,
  'next_payment_date': instance.nextPaymentDate,
  'disbursement_date': instance.disbursementDate,
  'maturity_date': instance.maturityDate,
  'start_date': instance.startDate,
  'end_date': instance.endDate,
  'interest_calculation_method': instance.interestCalculationMethod,
  'missed_payments': instance.missedPayments,
  'late_payments': instance.latePayments,
  'payments': instance.payments,
  'created_at': instance.createdAt,
  'updated_at': instance.updatedAt,
};

PaymentModel _$PaymentModelFromJson(Map<String, dynamic> json) => PaymentModel(
  id: json['id'] as String?,
  loanId: json['loan_id'] as String?,
  installmentNumber: (json['installment_number'] as num?)?.toInt(),
  paymentDate: json['payment_date'] as String?,
  dueDate: json['due_date'] as String?,
  amountDue: (json['amount_due'] as num?)?.toDouble(),
  amountPaid: (json['amount_paid'] as num?)?.toDouble(),
  principalComponent: (json['principal_component'] as num?)?.toDouble(),
  interestComponent: (json['interest_component'] as num?)?.toDouble(),
  status: json['status'] as String?,
  paymentMethod: json['payment_method'] as String?,
  transactionRef: json['transaction_ref'] as String?,
  isLate: json['is_late'] as bool?,
  daysOverdue: (json['days_overdue'] as num?)?.toInt(),
  createdAt: json['created_at'] as String?,
);

Map<String, dynamic> _$PaymentModelToJson(PaymentModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'loan_id': instance.loanId,
      'installment_number': instance.installmentNumber,
      'payment_date': instance.paymentDate,
      'due_date': instance.dueDate,
      'amount_due': instance.amountDue,
      'amount_paid': instance.amountPaid,
      'principal_component': instance.principalComponent,
      'interest_component': instance.interestComponent,
      'status': instance.status,
      'payment_method': instance.paymentMethod,
      'transaction_ref': instance.transactionRef,
      'is_late': instance.isLate,
      'days_overdue': instance.daysOverdue,
      'created_at': instance.createdAt,
    };
