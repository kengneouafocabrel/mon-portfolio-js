// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bien_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BienModel _$BienModelFromJson(Map<String, dynamic> json) => BienModel(
      bienId: json['id'] as String,
      ownerId: json['ownerId'] as String,
      reference: json['reference'] as String,
      type: json['type'] as String,
      address: json['address'] as String,
      city: json['city'] as String,
      postalCode: json['postalCode'] as String,
      country: json['country'] as String,
      surface: (json['surface'] as num).toDouble(),
      rooms: (json['rooms'] as num).toInt(),
      bedrooms: (json['bedrooms'] as num).toInt(),
      bathrooms: (json['bathrooms'] as num).toInt(),
      rentAmount: (json['rentAmount'] as num).toDouble(),
      chargesAmount: (json['chargesAmount'] as num).toDouble(),
      securityDeposit: (json['securityDeposit'] as num).toDouble(),
      description: json['description'] as String?,
      features:
          (json['features'] as List<dynamic>).map((e) => e as String).toList(),
      images:
          (json['images'] as List<dynamic>).map((e) => e as String).toList(),
      status: json['status'] as String,
      availabilityDate: json['availabilityDate'] == null
          ? null
          : DateTime.parse(json['availabilityDate'] as String),
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );

Map<String, dynamic> _$BienModelToJson(BienModel instance) => <String, dynamic>{
      'ownerId': instance.ownerId,
      'reference': instance.reference,
      'type': instance.type,
      'address': instance.address,
      'city': instance.city,
      'postalCode': instance.postalCode,
      'country': instance.country,
      'surface': instance.surface,
      'rooms': instance.rooms,
      'bedrooms': instance.bedrooms,
      'bathrooms': instance.bathrooms,
      'rentAmount': instance.rentAmount,
      'chargesAmount': instance.chargesAmount,
      'securityDeposit': instance.securityDeposit,
      'description': instance.description,
      'features': instance.features,
      'images': instance.images,
      'status': instance.status,
      'availabilityDate': instance.availabilityDate?.toIso8601String(),
      'id': instance.bienId,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
    };
