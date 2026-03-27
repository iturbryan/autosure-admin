// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'vehicle_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

VehicleMake _$VehicleMakeFromJson(Map<String, dynamic> json) => VehicleMake(
  id: json['id'] as String,
  name: json['name'] as String,
  country: json['country'] as String?,
  active: json['active'] as bool?,
);

Map<String, dynamic> _$VehicleMakeToJson(VehicleMake instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'country': instance.country,
      'active': instance.active,
    };

VehicleModelRef _$VehicleModelRefFromJson(Map<String, dynamic> json) =>
    VehicleModelRef(
      id: json['id'] as String,
      name: json['name'] as String,
      makeId: json['make_id'] as String?,
      make:
          json['make'] == null
              ? null
              : VehicleMake.fromJson(json['make'] as Map<String, dynamic>),
      bodyType: json['body_type'] as String?,
      engineSizeCc: (json['engine_size_cc'] as num?)?.toInt(),
      fuelType: json['fuel_type'] as String?,
      turbo: json['turbo'] as bool?,
      active: json['active'] as bool?,
    );

Map<String, dynamic> _$VehicleModelRefToJson(VehicleModelRef instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'make_id': instance.makeId,
      'make': instance.make,
      'body_type': instance.bodyType,
      'engine_size_cc': instance.engineSizeCc,
      'fuel_type': instance.fuelType,
      'turbo': instance.turbo,
      'active': instance.active,
    };

VehicleStockSheet _$VehicleStockSheetFromJson(Map<String, dynamic> json) =>
    VehicleStockSheet(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      active: json['active'] as bool?,
    );

Map<String, dynamic> _$VehicleStockSheetToJson(VehicleStockSheet instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'description': instance.description,
      'active': instance.active,
    };

VehicleModel _$VehicleModelFromJson(Map<String, dynamic> json) => VehicleModel(
  id: json['id'] as String?,
  registrationNumber: json['registration_number'] as String?,
  vinNumber: json['vin_number'] as String?,
  engineNumber: json['engine_number'] as String?,
  make:
      json['make'] == null
          ? null
          : VehicleMake.fromJson(json['make'] as Map<String, dynamic>),
  stockSheet:
      json['stock_sheet'] == null
          ? null
          : VehicleStockSheet.fromJson(
            json['stock_sheet'] as Map<String, dynamic>,
          ),
  model:
      json['model'] == null
          ? null
          : VehicleModelRef.fromJson(json['model'] as Map<String, dynamic>),
  makeId: json['make_id'] as String?,
  makeName: json['make_name'] as String?,
  modelId: json['model_id'] as String?,
  modelName: json['model_name'] as String?,
  year: (json['year'] as num?)?.toInt(),
  color: json['color'] as String?,
  mileage: (json['mileage'] as num?)?.toInt(),
  condition: json['condition'] as String?,
  marketValue: (json['market_value'] as num?)?.toDouble(),
  available: json['available'] as bool?,
  gpsTrackerId: json['gps_tracker_id'] as String?,
  dealerId: json['dealer_id'] as String?,
  dealerName: json['dealer_name'] as String?,
  status: json['status'] as String?,
  assignedTo: json['assigned_to'] as String?,
  assignedApplicationId: json['assigned_application_id'] as String?,
  bodyType: json['body_type'] as String?,
  fuelType: json['fuel_type'] as String?,
  createdAt: json['created_at'] as String?,
  updatedAt: json['updated_at'] as String?,
);

Map<String, dynamic> _$VehicleModelToJson(VehicleModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'registration_number': instance.registrationNumber,
      'vin_number': instance.vinNumber,
      'engine_number': instance.engineNumber,
      'make': instance.make,
      'model': instance.model,
      'stock_sheet': instance.stockSheet,
      'make_id': instance.makeId,
      'make_name': instance.makeName,
      'model_id': instance.modelId,
      'model_name': instance.modelName,
      'year': instance.year,
      'color': instance.color,
      'mileage': instance.mileage,
      'condition': instance.condition,
      'market_value': instance.marketValue,
      'available': instance.available,
      'gps_tracker_id': instance.gpsTrackerId,
      'dealer_id': instance.dealerId,
      'dealer_name': instance.dealerName,
      'status': instance.status,
      'assigned_to': instance.assignedTo,
      'assigned_application_id': instance.assignedApplicationId,
      'body_type': instance.bodyType,
      'fuel_type': instance.fuelType,
      'created_at': instance.createdAt,
      'updated_at': instance.updatedAt,
    };
