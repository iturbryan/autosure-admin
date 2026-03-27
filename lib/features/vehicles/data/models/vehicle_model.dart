import 'package:json_annotation/json_annotation.dart';

part 'vehicle_model.g.dart';

@JsonSerializable()
class VehicleMake {
  final String id;
  final String name;
  final String? country;
  final bool? active;

  VehicleMake({required this.id, required this.name, this.country, this.active});

  factory VehicleMake.fromJson(Map<String, dynamic> json) => _$VehicleMakeFromJson(json);
  Map<String, dynamic> toJson() => _$VehicleMakeToJson(this);
}

@JsonSerializable()
class VehicleModelRef {
  final String id;
  final String name;
  @JsonKey(name: 'make_id')
  final String? makeId;
  final VehicleMake? make;
  @JsonKey(name: 'body_type')
  final String? bodyType;
  @JsonKey(name: 'engine_size_cc')
  final int? engineSizeCc;
  @JsonKey(name: 'fuel_type')
  final String? fuelType;
  final bool? turbo;
  final bool? active;

  VehicleModelRef({
    required this.id,
    required this.name,
    this.makeId,
    this.make,
    this.bodyType,
    this.engineSizeCc,
    this.fuelType,
    this.turbo,
    this.active,
  });

  factory VehicleModelRef.fromJson(Map<String, dynamic> json) => _$VehicleModelRefFromJson(json);
  Map<String, dynamic> toJson() => _$VehicleModelRefToJson(this);
}

@JsonSerializable()
class VehicleStockSheet {
  final String id;
  final String name;
  final String? description;
  final bool? active;

  VehicleStockSheet({required this.id, required this.name, this.description, this.active});

  factory VehicleStockSheet.fromJson(Map<String, dynamic> json) => _$VehicleStockSheetFromJson(json);
  Map<String, dynamic> toJson() => _$VehicleStockSheetToJson(this);
}

@JsonSerializable()
class VehicleModel {
  final String? id;
  @JsonKey(name: 'registration_number')
  final String? registrationNumber;
  @JsonKey(name: 'vin_number')
  final String? vinNumber;
  @JsonKey(name: 'engine_number')
  final String? engineNumber;
  // Nested objects from API
  final VehicleMake? make;
  final VehicleModelRef? model;
  @JsonKey(name: 'stock_sheet')
  final VehicleStockSheet? stockSheet;
  // Legacy flat fields (backward compatibility)
  @JsonKey(name: 'make_id')
  final String? makeId;
  @JsonKey(name: 'make_name')
  final String? makeName;
  @JsonKey(name: 'model_id')
  final String? modelId;
  @JsonKey(name: 'model_name')
  final String? modelName;
  final int? year;
  final String? color;
  final int? mileage;
  final String? condition;
  @JsonKey(name: 'market_value')
  final double? marketValue;
  final bool? available;
  @JsonKey(name: 'gps_tracker_id')
  final String? gpsTrackerId;
  @JsonKey(name: 'dealer_id')
  final String? dealerId;
  @JsonKey(name: 'dealer_name')
  final String? dealerName;
  final String? status;
  @JsonKey(name: 'assigned_to')
  final String? assignedTo;
  @JsonKey(name: 'assigned_application_id')
  final String? assignedApplicationId;
  // Legacy flat fields for body/fuel (fallback)
  @JsonKey(name: 'body_type')
  final String? bodyType;
  @JsonKey(name: 'fuel_type')
  final String? fuelType;
  @JsonKey(name: 'created_at')
  final String? createdAt;
  @JsonKey(name: 'updated_at')
  final String? updatedAt;

  VehicleModel({
    this.id,
    this.registrationNumber,
    this.vinNumber,
    this.engineNumber,
    this.make,
    this.stockSheet,
    this.model,
    this.makeId,
    this.makeName,
    this.modelId,
    this.modelName,
    this.year,
    this.color,
    this.mileage,
    this.condition,
    this.marketValue,
    this.available,
    this.gpsTrackerId,
    this.dealerId,
    this.dealerName,
    this.status,
    this.assignedTo,
    this.assignedApplicationId,
    this.bodyType,
    this.fuelType,
    this.createdAt,
    this.updatedAt,
  });

  /// Effective make name from nested make or legacy flat field
  String? get effectiveMakeName => make?.name ?? makeName;

  /// Effective make ID from nested make or legacy flat field
  String? get effectiveMakeId => make?.id ?? makeId;

  /// Effective model name from nested model or legacy flat field
  String? get effectiveModelName => model?.name ?? modelName;

  /// Effective model ID from nested model or legacy flat field
  String? get effectiveModelId => model?.id ?? modelId;

  /// Effective body type from nested model or legacy flat field
  String? get effectiveBodyType => model?.bodyType ?? bodyType;

  /// Effective fuel type from nested model or legacy flat field
  String? get effectiveFuelType => model?.fuelType ?? fuelType;

  /// Engine size from nested model
  int? get effectiveEngineSizeCc => model?.engineSizeCc;

  /// Turbo from nested model
  bool? get effectiveTurbo => model?.turbo;

  /// Make country from nested make
  String? get effectiveMakeCountry => make?.country ?? model?.make?.country;

  String get displayName =>
      '${effectiveMakeName ?? ''} ${effectiveModelName ?? ''} ${year ?? ''}'.trim();

  bool get isAvailable => available == true || status == 'AVAILABLE' || assignedTo == null;

  factory VehicleModel.fromJson(Map<String, dynamic> json) => _$VehicleModelFromJson(json);
  Map<String, dynamic> toJson() => _$VehicleModelToJson(this);
}
