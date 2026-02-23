// lib/data/models/contrat_model.dart
import 'package:immobilier_app/domain/entities/contrat_entity.dart';
import 'package:json_annotation/json_annotation.dart';

part 'contrat_model.g.dart';

@JsonSerializable()
class ContratModel extends ContratEntity {
  @JsonKey(name: 'id')
  final String contratId;

  @JsonKey(name: 'createdAt')
  final DateTime createdAt;

  @JsonKey(name: 'updatedAt')
  final DateTime updatedAt;

  ContratModel({
    required this.contratId,
    required super.bienId,
    required super.tenantId,
    required super.ownerId,
    required super.contractNumber,
    required super.startDate,
    required super.endDate,
    required super.durationMonths,
    required super.monthlyRent,
    required super.securityDeposit,
    required super.paymentDay,
    required super.paymentMethod,
    required super.terms,
    required super.status,
    super.renewalDate,
    super.terminationDate,
    super.terminationReason,
    required this.createdAt,
    required this.updatedAt,
  }) : super(id: contratId);

  factory ContratModel.fromJson(Map<String, dynamic> json) =>
      _$ContratModelFromJson(json);

  Map<String, dynamic> toJson() => _$ContratModelToJson(this);

  ContratModel copyWith({
    String? contratId,
    String? bienId,
    String? tenantId,
    String? ownerId,
    String? contractNumber,
    DateTime? startDate,
    DateTime? endDate,
    int? durationMonths,
    double? monthlyRent,
    double? securityDeposit,
    int? paymentDay,
    String? paymentMethod,
    String? terms,
    String? status,
    DateTime? renewalDate,
    DateTime? terminationDate,
    String? terminationReason,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ContratModel(
      contratId: contratId ?? this.contratId,
      bienId: bienId ?? this.bienId,
      tenantId: tenantId ?? this.tenantId,
      ownerId: ownerId ?? this.ownerId,
      contractNumber: contractNumber ?? this.contractNumber,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      durationMonths: durationMonths ?? this.durationMonths,
      monthlyRent: monthlyRent ?? this.monthlyRent,
      securityDeposit: securityDeposit ?? this.securityDeposit,
      paymentDay: paymentDay ?? this.paymentDay,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      terms: terms ?? this.terms,
      status: status ?? this.status,
      renewalDate: renewalDate ?? this.renewalDate,
      terminationDate: terminationDate ?? this.terminationDate,
      terminationReason: terminationReason ?? this.terminationReason,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool get isActive => status == 'active';

  @override
  bool get isExpired => endDate.isBefore(DateTime.now());

  @override
  bool get needsRenewal {
    final now = DateTime.now();
    final daysUntilEnd = endDate.difference(now).inDays;
    return daysUntilEnd <= 30 && daysUntilEnd > 0;
  }

  @override
  Duration get timeRemaining => endDate.difference(DateTime.now());

  @override
  String toString() {
    return 'ContratModel(contractNumber: $contractNumber, status: $status, startDate: $startDate, endDate: $endDate)';
  }
}
