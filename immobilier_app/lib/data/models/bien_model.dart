// lib/data/models/bien_model.dart
import 'package:immobilier_app/domain/entities/bien_entity.dart';
import 'package:json_annotation/json_annotation.dart';

part 'bien_model.g.dart';

@JsonSerializable()
class BienModel extends BienEntity {
  @JsonKey(name: 'id')
  final String bienId;

  @JsonKey(name: 'createdAt')
  final DateTime createdAt;

  @JsonKey(name: 'updatedAt')
  final DateTime updatedAt;

  BienModel({
    required this.bienId,
    required super.ownerId,
    required super.reference,
    required super.type,
    required super.address,
    required super.city,
    required super.postalCode,
    required super.country,
    required super.surface,
    required super.rooms,
    required super.bedrooms,
    required super.bathrooms,
    required super.rentAmount,
    required super.chargesAmount,
    required super.securityDeposit,
    super.description,
    required super.features,
    required super.images,
    required super.status,
    super.availabilityDate,
    required this.createdAt,
    required this.updatedAt,
  }) : super(id: bienId);

  factory BienModel.fromJson(Map<String, dynamic> json) =>
      _$BienModelFromJson(json);

  Map<String, dynamic> toJson() => _$BienModelToJson(this);

  BienModel copyWith({
    String? bienId,
    String? ownerId,
    String? reference,
    String? type,
    String? address,
    String? city,
    String? postalCode,
    String? country,
    double? surface,
    int? rooms,
    int? bedrooms,
    int? bathrooms,
    double? rentAmount,
    double? chargesAmount,
    double? securityDeposit,
    String? description,
    List<String>? features,
    List<String>? images,
    String? status,
    DateTime? availabilityDate,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return BienModel(
      bienId: bienId ?? this.bienId,
      ownerId: ownerId ?? this.ownerId,
      reference: reference ?? this.reference,
      type: type ?? this.type,
      address: address ?? this.address,
      city: city ?? this.city,
      postalCode: postalCode ?? this.postalCode,
      country: country ?? this.country,
      surface: surface ?? this.surface,
      rooms: rooms ?? this.rooms,
      bedrooms: bedrooms ?? this.bedrooms,
      bathrooms: bathrooms ?? this.bathrooms,
      rentAmount: rentAmount ?? this.rentAmount,
      chargesAmount: chargesAmount ?? this.chargesAmount,
      securityDeposit: securityDeposit ?? this.securityDeposit,
      description: description ?? this.description,
      features: features ?? this.features,
      images: images ?? this.images,
      status: status ?? this.status,
      availabilityDate: availabilityDate ?? this.availabilityDate,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool get isAvailable => status == 'available';

  @override
  String get fullAddress => '$address, $postalCode $city, $country';

  @override
  double get totalAmount => rentAmount + chargesAmount;

  @override
  String toString() {
    return 'BienModel(reference: $reference, type: $type, address: $address, status: $status)';
  }
}
