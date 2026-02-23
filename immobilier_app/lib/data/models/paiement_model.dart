import 'package:immobilier_app/domain/entities/paiement_entity.dart';
import 'package:json_annotation/json_annotation.dart';

part 'paiement_model.g.dart';

@JsonSerializable()
class PaiementModel extends PaiementEntity {
  @JsonKey(name: 'id')
  final String paiementId;

  @JsonKey(name: 'createdAt')
  final DateTime createdAt;

  @JsonKey(name: 'updatedAt')
  final DateTime updatedAt;

  PaiementModel({
    required this.paiementId,
    required super.contratId,
    required super.bienId,
    required super.tenantId,
    required super.ownerId,
    required super.reference,
    required super.montant,
    required super.datePaiement,
    super.dueDate,
    super.paymentDate,
    required super.paymentMethod,
    required super.status,
    super.transactionId,
    super.receiptUrl,
    super.notes,
    required this.createdAt,
    required this.updatedAt,
  }) : super(id: paiementId);

  factory PaiementModel.fromJson(Map<String, dynamic> json) =>
      _$PaiementModelFromJson(json);

  Map<String, dynamic> toJson() => _$PaiementModelToJson(this);

  PaiementModel copyWith({
    String? paiementId,
    String? contratId,
    String? bienId,
    String? tenantId,
    String? ownerId,
    String? reference,
    double? montant,
    DateTime? datePaiement,
    DateTime? dueDate,
    DateTime? paymentDate,
    String? paymentMethod,
    String? status,
    String? transactionId,
    String? receiptUrl,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return PaiementModel(
      paiementId: paiementId ?? this.paiementId,
      contratId: contratId ?? this.contratId,
      bienId: bienId ?? this.bienId,
      tenantId: tenantId ?? this.tenantId,
      ownerId: ownerId ?? this.ownerId,
      reference: reference ?? this.reference,
      montant: montant ?? this.montant,
      datePaiement: datePaiement ?? this.datePaiement,
      dueDate: dueDate ?? this.dueDate,
      paymentDate: paymentDate ?? this.paymentDate,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      status: status ?? this.status,
      transactionId: transactionId ?? this.transactionId,
      receiptUrl: receiptUrl ?? this.receiptUrl,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool get isPaid => status == 'paid';

  @override
  bool get isPending => status == 'pending';

  bool get isOverdue => status == 'overdue';

  int get daysOverdue {
    if (isPaid) return 0;
    if (dueDate == null) return 0;
    final now = DateTime.now();
    return dueDate!.isBefore(now) ? now.difference(dueDate!).inDays : 0;
  }

  @override
  String toString() {
    return 'PaiementModel(reference: $reference, montant: $montant, status: $status)';
  }
}
