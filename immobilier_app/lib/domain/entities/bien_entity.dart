class BienEntity {
  final String id;
  final String ownerId;
  final String reference;
  final String type;
  final String address;
  final String city;
  final String postalCode;
  final String country;
  final double surface;
  final int rooms;
  final int bedrooms;
  final int bathrooms;
  final double rentAmount;
  final double chargesAmount;
  final double securityDeposit;
  final String? description;
  final List<String> features;
  final List<String> images;
  final String status;
  final DateTime? availabilityDate;

  BienEntity({
    required this.id,
    required this.ownerId,
    required this.reference,
    required this.type,
    required this.address,
    required this.city,
    required this.postalCode,
    required this.country,
    required this.surface,
    required this.rooms,
    required this.bedrooms,
    required this.bathrooms,
    required this.rentAmount,
    required this.chargesAmount,
    required this.securityDeposit,
    this.description,
    required this.features,
    required this.images,
    required this.status,
    this.availabilityDate,
  });

  String get fullAddress => '$address, $postalCode $city, $country';
  double get totalAmount => rentAmount + chargesAmount;
  bool get isAvailable => status == 'available';
  bool get isOccupied => status == 'occupied';
  bool get isUnderMaintenance => status == 'maintenance';
}
