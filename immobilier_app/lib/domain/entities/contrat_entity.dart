class ContratEntity {
  final String id;
  final String bienId;
  final String tenantId;
  final String ownerId;
  final String contractNumber;
  final DateTime startDate;
  final DateTime endDate;
  final int durationMonths;
  final double monthlyRent;
  final double securityDeposit;
  final int paymentDay;
  final String paymentMethod;
  final String terms;
  final String status;
  final DateTime? renewalDate;
  final DateTime? terminationDate;
  final String? terminationReason;

  ContratEntity({
    required this.id,
    required this.bienId,
    required this.tenantId,
    required this.ownerId,
    required this.contractNumber,
    required this.startDate,
    required this.endDate,
    required this.durationMonths,
    required this.monthlyRent,
    required this.securityDeposit,
    required this.paymentDay,
    required this.paymentMethod,
    required this.terms,
    required this.status,
    this.renewalDate,
    this.terminationDate,
    this.terminationReason,
  });

  bool get isActive => status == 'active';
  bool get isExpired => endDate.isBefore(DateTime.now());
  bool get isTerminated => status == 'terminated';
  bool get needsRenewal {
    final now = DateTime.now();
    final daysUntilEnd = endDate.difference(now).inDays;
    return daysUntilEnd <= 30 && daysUntilEnd > 0;
  }

  Duration get timeRemaining => endDate.difference(DateTime.now());
}
