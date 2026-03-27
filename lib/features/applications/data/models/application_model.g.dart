// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'application_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

VehicleMakeModel _$VehicleMakeModelFromJson(Map<String, dynamic> json) =>
    VehicleMakeModel(
      id: json['id'] as String?,
      name: json['name'] as String?,
      country: json['country'] as String?,
      active: json['active'] as bool?,
    );

Map<String, dynamic> _$VehicleMakeModelToJson(VehicleMakeModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'country': instance.country,
      'active': instance.active,
    };

VehicleModelModel _$VehicleModelModelFromJson(Map<String, dynamic> json) =>
    VehicleModelModel(
      id: json['id'] as String?,
      make:
          json['make'] == null
              ? null
              : VehicleMakeModel.fromJson(json['make'] as Map<String, dynamic>),
      name: json['name'] as String?,
      bodyType: json['body_type'] as String?,
      engineSizeCc: (json['engine_size_cc'] as num?)?.toInt(),
      fuelType: json['fuel_type'] as String?,
      turbo: json['turbo'] as bool?,
      active: json['active'] as bool?,
    );

Map<String, dynamic> _$VehicleModelModelToJson(VehicleModelModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'make': instance.make,
      'name': instance.name,
      'body_type': instance.bodyType,
      'engine_size_cc': instance.engineSizeCc,
      'fuel_type': instance.fuelType,
      'turbo': instance.turbo,
      'active': instance.active,
    };

StockSheetModel _$StockSheetModelFromJson(Map<String, dynamic> json) =>
    StockSheetModel(
      id: json['id'] as String?,
      name: json['name'] as String?,
      description: json['description'] as String?,
      active: json['active'] as bool?,
      createdAt: json['created_at'] as String?,
      updatedAt: json['updated_at'] as String?,
    );

Map<String, dynamic> _$StockSheetModelToJson(StockSheetModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'description': instance.description,
      'active': instance.active,
      'created_at': instance.createdAt,
      'updated_at': instance.updatedAt,
    };

VehicleDetailModel _$VehicleDetailModelFromJson(Map<String, dynamic> json) =>
    VehicleDetailModel(
      id: json['id'] as String?,
      registrationNumber: json['registration_number'] as String?,
      vinNumber: json['vin_number'] as String?,
      engineNumber: json['engine_number'] as String?,
      make:
          json['make'] == null
              ? null
              : VehicleMakeModel.fromJson(json['make'] as Map<String, dynamic>),
      model:
          json['model'] == null
              ? null
              : VehicleModelModel.fromJson(
                json['model'] as Map<String, dynamic>,
              ),
      year: (json['year'] as num?)?.toInt(),
      color: json['color'] as String?,
      mileage: (json['mileage'] as num?)?.toInt(),
      condition: json['condition'] as String?,
      marketValue: (json['market_value'] as num?)?.toDouble(),
      available: json['available'] as bool?,
      stockSheet:
          json['stock_sheet'] == null
              ? null
              : StockSheetModel.fromJson(
                json['stock_sheet'] as Map<String, dynamic>,
              ),
      createdAt: json['created_at'] as String?,
      updatedAt: json['updated_at'] as String?,
    );

Map<String, dynamic> _$VehicleDetailModelToJson(VehicleDetailModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'registration_number': instance.registrationNumber,
      'vin_number': instance.vinNumber,
      'engine_number': instance.engineNumber,
      'make': instance.make,
      'model': instance.model,
      'year': instance.year,
      'color': instance.color,
      'mileage': instance.mileage,
      'condition': instance.condition,
      'market_value': instance.marketValue,
      'available': instance.available,
      'stock_sheet': instance.stockSheet,
      'created_at': instance.createdAt,
      'updated_at': instance.updatedAt,
    };

StatusHistoryModel _$StatusHistoryModelFromJson(Map<String, dynamic> json) =>
    StatusHistoryModel(
      id: json['id'] as String?,
      status: json['status'] as String?,
      notes: json['notes'] as String?,
      changedBy: json['changed_by'] as String?,
      createdAt: json['created_at'] as String?,
    );

Map<String, dynamic> _$StatusHistoryModelToJson(StatusHistoryModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'status': instance.status,
      'notes': instance.notes,
      'changed_by': instance.changedBy,
      'created_at': instance.createdAt,
    };

AssignedAgentModel _$AssignedAgentModelFromJson(Map<String, dynamic> json) =>
    AssignedAgentModel(
      id: json['id'] as String?,
      email: json['email'] as String?,
      displayName: json['display_name'] as String?,
      role: json['role'] as String?,
      enabled: json['enabled'] as bool?,
      customerId: json['customer_id'] as String?,
    );

Map<String, dynamic> _$AssignedAgentModelToJson(AssignedAgentModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'email': instance.email,
      'display_name': instance.displayName,
      'role': instance.role,
      'enabled': instance.enabled,
      'customer_id': instance.customerId,
    };

BranchModel _$BranchModelFromJson(Map<String, dynamic> json) => BranchModel(
  id: json['id'] as String?,
  name: json['name'] as String?,
  address: json['address'] as String?,
  active: json['active'] as bool?,
  createdAt: json['created_at'] as String?,
  updatedAt: json['updated_at'] as String?,
);

Map<String, dynamic> _$BranchModelToJson(BranchModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'address': instance.address,
      'active': instance.active,
      'created_at': instance.createdAt,
      'updated_at': instance.updatedAt,
    };

ApplicationModel _$ApplicationModelFromJson(
  Map<String, dynamic> json,
) => ApplicationModel(
  id: json['id'] as String?,
  applicationNumber: json['application_number'] as String?,
  customerId: json['customer_id'] as String?,
  customer:
      json['customer'] == null
          ? null
          : CustomerModel.fromJson(json['customer'] as Map<String, dynamic>),
  customerName: json['customer_name'] as String?,
  customerEmail: json['customer_email'] as String?,
  customerPhone: json['customer_phone'] as String?,
  nationalId: json['national_id'] as String?,
  vehicleId: json['vehicle_id'] as String?,
  vehicle:
      json['vehicle'] == null
          ? null
          : VehicleDetailModel.fromJson(
            json['vehicle'] as Map<String, dynamic>,
          ),
  vehicleMake: json['vehicle_make'] as String?,
  vehicleModel: json['vehicle_model'] as String?,
  vehicleYear: (json['vehicle_year'] as num?)?.toInt(),
  vehiclePrice: (json['vehicle_price'] as num?)?.toDouble(),
  depositAmount: (json['deposit_amount'] as num?)?.toDouble(),
  loanAmount: (json['loan_amount'] as num?)?.toDouble(),
  repaymentPeriodMonths: (json['repayment_period_months'] as num?)?.toInt(),
  monthlyInstallment: (json['monthly_installment'] as num?)?.toDouble(),
  interestRate: (json['interest_rate'] as num?)?.toDouble(),
  employer: json['employer'] as String?,
  monthlyIncome: (json['monthly_income'] as num?)?.toDouble(),
  employmentType: json['employment_type'] as String?,
  status: json['status'] as String?,
  riskScore: (json['risk_score'] as num?)?.toDouble(),
  riskLevel: json['risk_level'] as String?,
  fraudScore: (json['fraud_score'] as num?)?.toDouble(),
  riskDecision: json['risk_decision'] as String?,
  fraudFlags:
      (json['fraud_flags'] as List<dynamic>?)?.map((e) => e as String).toList(),
  statusHistory:
      (json['status_history'] as List<dynamic>?)
          ?.map((e) => StatusHistoryModel.fromJson(e as Map<String, dynamic>))
          .toList(),
  decisionReason: json['decision_reason'] as String?,
  decidedBy: json['decided_by'] as String?,
  decidedAt: json['decided_at'] as String?,
  assignedAgentId: json['assigned_agent_id'] as String?,
  assignedAgent:
      json['assigned_agent'] == null
          ? null
          : AssignedAgentModel.fromJson(
            json['assigned_agent'] as Map<String, dynamic>,
          ),
  branchId: json['branch_id'] as String?,
  branch:
      json['branch'] == null
          ? null
          : BranchModel.fromJson(json['branch'] as Map<String, dynamic>),
  deviceFingerprint: json['device_fingerprint'] as String?,
  createdAt: json['created_at'] as String?,
  updatedAt: json['updated_at'] as String?,
);

Map<String, dynamic> _$ApplicationModelToJson(ApplicationModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'application_number': instance.applicationNumber,
      'customer_id': instance.customerId,
      'customer': instance.customer,
      'customer_name': instance.customerName,
      'customer_email': instance.customerEmail,
      'customer_phone': instance.customerPhone,
      'national_id': instance.nationalId,
      'vehicle_id': instance.vehicleId,
      'vehicle': instance.vehicle,
      'vehicle_make': instance.vehicleMake,
      'vehicle_model': instance.vehicleModel,
      'vehicle_year': instance.vehicleYear,
      'vehicle_price': instance.vehiclePrice,
      'deposit_amount': instance.depositAmount,
      'loan_amount': instance.loanAmount,
      'repayment_period_months': instance.repaymentPeriodMonths,
      'monthly_installment': instance.monthlyInstallment,
      'interest_rate': instance.interestRate,
      'employer': instance.employer,
      'monthly_income': instance.monthlyIncome,
      'employment_type': instance.employmentType,
      'status': instance.status,
      'risk_score': instance.riskScore,
      'risk_level': instance.riskLevel,
      'fraud_score': instance.fraudScore,
      'risk_decision': instance.riskDecision,
      'fraud_flags': instance.fraudFlags,
      'status_history': instance.statusHistory,
      'decision_reason': instance.decisionReason,
      'decided_by': instance.decidedBy,
      'decided_at': instance.decidedAt,
      'assigned_agent_id': instance.assignedAgentId,
      'assigned_agent': instance.assignedAgent,
      'branch_id': instance.branchId,
      'branch': instance.branch,
      'device_fingerprint': instance.deviceFingerprint,
      'created_at': instance.createdAt,
      'updated_at': instance.updatedAt,
    };

PaginatedApplications _$PaginatedApplicationsFromJson(
  Map<String, dynamic> json,
) => PaginatedApplications(
  content:
      (json['content'] as List<dynamic>)
          .map((e) => ApplicationModel.fromJson(e as Map<String, dynamic>))
          .toList(),
  totalElements: (json['total_elements'] as num?)?.toInt(),
  totalPages: (json['total_pages'] as num?)?.toInt(),
  page: (json['page'] as num?)?.toInt(),
  size: (json['size'] as num?)?.toInt(),
  last: json['last'] as bool?,
);

Map<String, dynamic> _$PaginatedApplicationsToJson(
  PaginatedApplications instance,
) => <String, dynamic>{
  'content': instance.content,
  'total_elements': instance.totalElements,
  'total_pages': instance.totalPages,
  'page': instance.page,
  'size': instance.size,
  'last': instance.last,
};
