import 'package:json_annotation/json_annotation.dart';
import '../../../customers/data/models/customer_model.dart';

part 'application_model.g.dart';

@JsonSerializable()
class VehicleMakeModel {
  final String? id;
  final String? name;
  final String? country;
  final bool? active;

  VehicleMakeModel({this.id, this.name, this.country, this.active});

  factory VehicleMakeModel.fromJson(Map<String, dynamic> json) =>
      _$VehicleMakeModelFromJson(json);
  Map<String, dynamic> toJson() => _$VehicleMakeModelToJson(this);
}

@JsonSerializable()
class VehicleModelModel {
  final String? id;
  final VehicleMakeModel? make;
  final String? name;
  @JsonKey(name: 'body_type')
  final String? bodyType;
  @JsonKey(name: 'engine_size_cc')
  final int? engineSizeCc;
  @JsonKey(name: 'fuel_type')
  final String? fuelType;
  final bool? turbo;
  final bool? active;

  VehicleModelModel({
    this.id,
    this.make,
    this.name,
    this.bodyType,
    this.engineSizeCc,
    this.fuelType,
    this.turbo,
    this.active,
  });

  factory VehicleModelModel.fromJson(Map<String, dynamic> json) =>
      _$VehicleModelModelFromJson(json);
  Map<String, dynamic> toJson() => _$VehicleModelModelToJson(this);
}

@JsonSerializable()
class StockSheetModel {
  final String? id;
  final String? name;
  final String? description;
  final bool? active;
  @JsonKey(name: 'created_at')
  final String? createdAt;
  @JsonKey(name: 'updated_at')
  final String? updatedAt;

  StockSheetModel({
    this.id,
    this.name,
    this.description,
    this.active,
    this.createdAt,
    this.updatedAt,
  });

  factory StockSheetModel.fromJson(Map<String, dynamic> json) =>
      _$StockSheetModelFromJson(json);
  Map<String, dynamic> toJson() => _$StockSheetModelToJson(this);
}

@JsonSerializable()
class VehicleDetailModel {
  final String? id;
  @JsonKey(name: 'registration_number')
  final String? registrationNumber;
  @JsonKey(name: 'vin_number')
  final String? vinNumber;
  @JsonKey(name: 'engine_number')
  final String? engineNumber;
  final VehicleMakeModel? make;
  final VehicleModelModel? model;
  final int? year;
  final String? color;
  final int? mileage;
  final String? condition;
  @JsonKey(name: 'market_value')
  final double? marketValue;
  final bool? available;
  @JsonKey(name: 'stock_sheet')
  final StockSheetModel? stockSheet;
  @JsonKey(name: 'created_at')
  final String? createdAt;
  @JsonKey(name: 'updated_at')
  final String? updatedAt;

  VehicleDetailModel({
    this.id,
    this.registrationNumber,
    this.vinNumber,
    this.engineNumber,
    this.make,
    this.model,
    this.year,
    this.color,
    this.mileage,
    this.condition,
    this.marketValue,
    this.available,
    this.stockSheet,
    this.createdAt,
    this.updatedAt,
  });

  String get displayName {
    final makeName = make?.name ?? '';
    final modelName = model?.name ?? '';
    final yr = year?.toString() ?? '';
    return '$makeName $modelName $yr'.trim();
  }

  factory VehicleDetailModel.fromJson(Map<String, dynamic> json) =>
      _$VehicleDetailModelFromJson(json);
  Map<String, dynamic> toJson() => _$VehicleDetailModelToJson(this);
}

@JsonSerializable()
class StatusHistoryModel {
  final String? id;
  final String? status;
  final String? notes;
  @JsonKey(name: 'changed_by')
  final String? changedBy;
  @JsonKey(name: 'created_at')
  final String? createdAt;

  StatusHistoryModel({this.id, this.status, this.notes, this.changedBy, this.createdAt});

  DateTime? get createdDate =>
      createdAt != null ? DateTime.tryParse(createdAt!) : null;

  factory StatusHistoryModel.fromJson(Map<String, dynamic> json) =>
      _$StatusHistoryModelFromJson(json);
  Map<String, dynamic> toJson() => _$StatusHistoryModelToJson(this);
}

@JsonSerializable()
class AssignedAgentModel {
  final String? id;
  final String? email;
  @JsonKey(name: 'display_name')
  final String? displayName;
  final String? role;
  final bool? enabled;
  @JsonKey(name: 'customer_id')
  final String? customerId;

  AssignedAgentModel({
    this.id,
    this.email,
    this.displayName,
    this.role,
    this.enabled,
    this.customerId,
  });

  factory AssignedAgentModel.fromJson(Map<String, dynamic> json) =>
      _$AssignedAgentModelFromJson(json);
  Map<String, dynamic> toJson() => _$AssignedAgentModelToJson(this);
}

@JsonSerializable()
class BranchModel {
  final String? id;
  final String? name;
  final String? address;
  final bool? active;
  @JsonKey(name: 'created_at')
  final String? createdAt;
  @JsonKey(name: 'updated_at')
  final String? updatedAt;

  BranchModel({
    this.id,
    this.name,
    this.address,
    this.active,
    this.createdAt,
    this.updatedAt,
  });

  factory BranchModel.fromJson(Map<String, dynamic> json) =>
      _$BranchModelFromJson(json);
  Map<String, dynamic> toJson() => _$BranchModelToJson(this);
}

@JsonSerializable()
class ApplicationModel {
  final String? id;
  @JsonKey(name: 'application_number')
  final String? applicationNumber;
  @JsonKey(name: 'customer_id')
  final String? customerId;
  final CustomerModel? customer;
  // Legacy flat fields (kept for backward compatibility)
  @JsonKey(name: 'customer_name')
  final String? customerName;
  @JsonKey(name: 'customer_email')
  final String? customerEmail;
  @JsonKey(name: 'customer_phone')
  final String? customerPhone;
  @JsonKey(name: 'national_id')
  final String? nationalId;
  @JsonKey(name: 'vehicle_id')
  final String? vehicleId;
  final VehicleDetailModel? vehicle;
  // Legacy flat fields (kept for backward compatibility)
  @JsonKey(name: 'vehicle_make')
  final String? vehicleMake;
  @JsonKey(name: 'vehicle_model')
  final String? vehicleModel;
  @JsonKey(name: 'vehicle_year')
  final int? vehicleYear;
  @JsonKey(name: 'vehicle_price')
  final double? vehiclePrice;
  @JsonKey(name: 'deposit_amount')
  final double? depositAmount;
  @JsonKey(name: 'loan_amount')
  final double? loanAmount;
  @JsonKey(name: 'repayment_period_months')
  final int? repaymentPeriodMonths;
  @JsonKey(name: 'monthly_installment')
  final double? monthlyInstallment;
  @JsonKey(name: 'interest_rate')
  final double? interestRate;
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
  @JsonKey(name: 'risk_decision')
  final String? riskDecision;
  @JsonKey(name: 'fraud_flags')
  final List<String>? fraudFlags;
  @JsonKey(name: 'status_history')
  final List<StatusHistoryModel>? statusHistory;
  @JsonKey(name: 'decision_reason')
  final String? decisionReason;
  @JsonKey(name: 'decided_by')
  final String? decidedBy;
  @JsonKey(name: 'decided_at')
  final String? decidedAt;
  @JsonKey(name: 'assigned_agent_id')
  final String? assignedAgentId;
  @JsonKey(name: 'assigned_agent')
  final AssignedAgentModel? assignedAgent;
  @JsonKey(name: 'branch_id')
  final String? branchId;
  final BranchModel? branch;
  @JsonKey(name: 'device_fingerprint')
  final String? deviceFingerprint;
  @JsonKey(name: 'created_at')
  final String? createdAt;
  @JsonKey(name: 'updated_at')
  final String? updatedAt;

  ApplicationModel({
    this.id,
    this.applicationNumber,
    this.customerId,
    this.customer,
    this.customerName,
    this.customerEmail,
    this.customerPhone,
    this.nationalId,
    this.vehicleId,
    this.vehicle,
    this.vehicleMake,
    this.vehicleModel,
    this.vehicleYear,
    this.vehiclePrice,
    this.depositAmount,
    this.loanAmount,
    this.repaymentPeriodMonths,
    this.monthlyInstallment,
    this.interestRate,
    this.employer,
    this.monthlyIncome,
    this.employmentType,
    this.status,
    this.riskScore,
    this.riskLevel,
    this.fraudScore,
    this.riskDecision,
    this.fraudFlags,
    this.statusHistory,
    this.decisionReason,
    this.decidedBy,
    this.decidedAt,
    this.assignedAgentId,
    this.assignedAgent,
    this.branchId,
    this.branch,
    this.deviceFingerprint,
    this.createdAt,
    this.updatedAt,
  });

  /// Returns customer full name from nested customer or legacy flat field
  String get effectiveCustomerName =>
      customer?.fullName.isNotEmpty == true ? customer!.fullName : (customerName ?? '');

  /// Returns customer email from nested customer or legacy flat field
  String? get effectiveCustomerEmail => customer?.email ?? customerEmail;

  /// Returns customer phone from nested customer or legacy flat field
  String? get effectiveCustomerPhone => customer?.phoneNumber ?? customerPhone;

  /// Returns customer national ID from nested customer or legacy flat field
  String? get effectiveNationalId => customer?.nationalId ?? nationalId;

  /// Builds a vehicle description from either the nested vehicle object or legacy flat fields
  String get vehicleDescription {
    if (vehicle != null) {
      return vehicle!.displayName;
    }
    return '${vehicleMake ?? ''} ${vehicleModel ?? ''} ${vehicleYear ?? ''}'.trim();
  }

  /// Returns vehicle registration number if available
  String? get registrationNumber => vehicle?.registrationNumber;

  /// Returns vehicle color if available
  String? get vehicleColor => vehicle?.color;

  /// Returns vehicle mileage if available
  int? get vehicleMileage => vehicle?.mileage;

  /// Returns vehicle condition if available
  String? get vehicleCondition => vehicle?.condition;

  /// Returns vehicle market value if available
  double? get vehicleMarketValue => vehicle?.marketValue;

  /// Returns the effective vehicle year from nested or flat
  int? get effectiveVehicleYear => vehicle?.year ?? vehicleYear;

  /// Returns effective vehicle price
  double? get effectiveVehiclePrice => vehiclePrice ?? vehicle?.marketValue;

  /// Returns loan amount (calculated if not present)
  double? get effectiveLoanAmount {
    if (loanAmount != null) return loanAmount;
    if (vehiclePrice != null && depositAmount != null) {
      return vehiclePrice! - depositAmount!;
    }
    return null;
  }

  /// Returns assigned agent display name
  String? get assignedAgentName => assignedAgent?.displayName;

  /// Returns branch name
  String? get branchName => branch?.name;

  /// Returns vehicle stock sheet name
  String? get stockSheetName => vehicle?.stockSheet?.name;

  DateTime? get createdDate =>
      createdAt != null ? DateTime.tryParse(createdAt!) : null;

  DateTime? get updatedDate =>
      updatedAt != null ? DateTime.tryParse(updatedAt!) : null;

  factory ApplicationModel.fromJson(Map<String, dynamic> json) =>
      _$ApplicationModelFromJson(json);
  Map<String, dynamic> toJson() => _$ApplicationModelToJson(this);
}

@JsonSerializable()
class PaginatedApplications {
  final List<ApplicationModel> content;
  @JsonKey(name: 'total_elements')
  final int? totalElements;
  @JsonKey(name: 'total_pages')
  final int? totalPages;
  final int? page;
  final int? size;
  final bool? last;

  PaginatedApplications({
    required this.content,
    this.totalElements,
    this.totalPages,
    this.page,
    this.size,
    this.last,
  });

  factory PaginatedApplications.fromJson(Map<String, dynamic> json) =>
      _$PaginatedApplicationsFromJson(json);
  Map<String, dynamic> toJson() => _$PaginatedApplicationsToJson(this);
}
