// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'paiement_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PaiementModel _$PaiementModelFromJson(Map<String, dynamic> json) =>
    PaiementModel(
      paiementId: json['id'] as String,
      contratId: json['contratId'] as String,
      bienId: json['bienId'] as String,
      tenantId: json['tenantId'] as String,
      ownerId: json['ownerId'] as String,
      reference: json['reference'] as String,
      montant: (json['montant'] as num).toDouble(),
      datePaiement: DateTime.parse(json['datePaiement'] as String),
      dueDate: json['dueDate'] == null
          ? null
          : DateTime.parse(json['dueDate'] as String),
      paymentDate: json['paymentDate'] == null
          ? null
          : DateTime.parse(json['paymentDate'] as String),
      paymentMethod: json['paymentMethod'] as String,
      status: json['status'] as String,
      transactionId: json['transactionId'] as String?,
      receiptUrl: json['receiptUrl'] as String?,
      notes: json['notes'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );

Map<String, dynamic> _$PaiementModelToJson(PaiementModel instance) =>
    <String, dynamic>{
      'contratId': instance.contratId,
      'bienId': instance.bienId,
      'tenantId': instance.tenantId,
      'ownerId': instance.ownerId,
      'reference': instance.reference,
      'montant': instance.montant,
      'datePaiement': instance.datePaiement.toIso8601String(),
      'dueDate': instance.dueDate?.toIso8601String(),
      'paymentDate': instance.paymentDate?.toIso8601String(),
      'paymentMethod': instance.paymentMethod,
      'status': instance.status,
      'transactionId': instance.transactionId,
      'receiptUrl': instance.receiptUrl,
      'notes': instance.notes,
      'id': instance.paiementId,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
    };
