class UserEntity {
  final String id;
  final String phone;
  final String? email;
  final String firstName;
  final String lastName;
  final String role;
  final String? profileImage;
  final bool isVerified;

  UserEntity({
    required this.id,
    required this.phone,
    this.email,
    required this.firstName,
    required this.lastName,
    required this.role,
    this.profileImage,
    required this.isVerified,
  });

  String get fullName => '$firstName $lastName';
  bool get isOwner => role == 'owner';
  bool get isTenant => role == 'tenant';
  bool get isAdmin => role == 'admin';
}
