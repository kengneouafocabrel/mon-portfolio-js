class PaiementEntity {
  final String id;
  final String contratId;
  final String bienId;
  final String tenantId;
  final String ownerId;
  final String reference;
  final double montant;
  final DateTime datePaiement;
  final DateTime? dueDate;
  final DateTime? paymentDate;
  final String paymentMethod;
  final String status;
  final String? transactionId;
  final String? receiptUrl;
  final String? notes;

  PaiementEntity({
    required this.id,
    required this.contratId,
    required this.bienId,
    required this.tenantId,
    required this.ownerId,
    required this.reference,
    required this.montant,
    required this.datePaiement,
    this.dueDate,
    this.paymentDate,
    required this.paymentMethod,
    required this.status,
    this.transactionId,
    this.receiptUrl,
    this.notes,
  });

  bool get isPaid => status == 'paid';
  bool get isPending => status == 'pending';
  bool get isLate {
    if (dueDate == null) return false;
    return DateTime.now().isAfter(dueDate!) && !isPaid;
  }
}
