// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'contrat_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ContratModel _$ContratModelFromJson(Map<String, dynamic> json) => ContratModel(
      contratId: json['id'] as String,
      bienId: json['bienId'] as String,
      tenantId: json['tenantId'] as String,
      ownerId: json['ownerId'] as String,
      contractNumber: json['contractNumber'] as String,
      startDate: DateTime.parse(json['startDate'] as String),
      endDate: DateTime.parse(json['endDate'] as String),
      durationMonths: (json['durationMonths'] as num).toInt(),
      monthlyRent: (json['monthlyRent'] as num).toDouble(),
      securityDeposit: (json['securityDeposit'] as num).toDouble(),
      paymentDay: (json['paymentDay'] as num).toInt(),
      paymentMethod: json['paymentMethod'] as String,
      terms: json['terms'] as String,
      status: json['status'] as String,
      renewalDate: json['renewalDate'] == null
          ? null
          : DateTime.parse(json['renewalDate'] as String),
      terminationDate: json['terminationDate'] == null
          ? null
          : DateTime.parse(json['terminationDate'] as String),
      terminationReason: json['terminationReason'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );

Map<String, dynamic> _$ContratModelToJson(ContratModel instance) =>
    <String, dynamic>{
      'bienId': instance.bienId,
      'tenantId': instance.tenantId,
      'ownerId': instance.ownerId,
      'contractNumber': instance.contractNumber,
      'startDate': instance.startDate.toIso8601String(),
      'endDate': instance.endDate.toIso8601String(),
      'durationMonths': instance.durationMonths,
      'monthlyRent': instance.monthlyRent,
      'securityDeposit': instance.securityDeposit,
      'paymentDay': instance.paymentDay,
      'paymentMethod': instance.paymentMethod,
      'terms': instance.terms,
      'status': instance.status,
      'renewalDate': instance.renewalDate?.toIso8601String(),
      'terminationDate': instance.terminationDate?.toIso8601String(),
      'terminationReason': instance.terminationReason,
      'id': instance.contratId,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
    };
