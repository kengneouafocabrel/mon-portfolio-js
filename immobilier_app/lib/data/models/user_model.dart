// lib/data/models/user_model.dart
import 'package:immobilier_app/domain/entities/user_entity.dart';
import 'package:json_annotation/json_annotation.dart';

part 'user_model.g.dart';

@JsonSerializable()
class UserModel extends UserEntity {
  @JsonKey(name: 'id')
  final String userId; // ID unique de l'utilisateur

  @JsonKey(name: 'phoneNumber')
  final String phone; // Numéro de téléphone

  @JsonKey(name: 'email')
  final String? email; // Email (optionnel)

  @JsonKey(name: 'firstName')
  final String firstName; // Prénom

  @JsonKey(name: 'lastName')
  final String lastName; // Nom de famille

  @JsonKey(name: 'role')
  final String role; // Rôle (propriétaire/locataire)

  @JsonKey(name: 'profileImage')
  final String? profileImage; // URL de l'image de profil

  @JsonKey(name: 'isVerified')
  final bool isVerified; // Vérification du compte

  @JsonKey(name: 'createdAt')
  final DateTime createdAt; // Date de création

  @JsonKey(name: 'updatedAt')
  final DateTime updatedAt; // Date de mise à jour

  // Constructeur
  UserModel({
    required this.userId,
    required this.phone,
    this.email,
    required this.firstName,
    required this.lastName,
    required this.role,
    this.profileImage,
    required this.isVerified,
    required this.createdAt,
    required this.updatedAt,
  }) : super(
          id: userId,
          phone: phone,
          email: email,
          firstName: firstName,
          lastName: lastName,
          role: role,
          profileImage: profileImage,
          isVerified: isVerified,
        );

  // Factory constructor pour créer une instance depuis JSON
  factory UserModel.fromJson(Map<String, dynamic> json) =>
      _$UserModelFromJson(json);

  // Méthode pour convertir en JSON
  Map<String, dynamic> toJson() => _$UserModelToJson(this);

  // Méthode pour créer une copie avec modifications
  UserModel copyWith({
    String? userId,
    String? phone,
    String? email,
    String? firstName,
    String? lastName,
    String? role,
    String? profileImage,
    bool? isVerified,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserModel(
      userId: userId ?? this.userId,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      role: role ?? this.role,
      profileImage: profileImage ?? this.profileImage,
      isVerified: isVerified ?? this.isVerified,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  // Méthode pour convertir en entité
  UserEntity toEntity() {
    return UserEntity(
      id: userId,
      phone: phone,
      email: email,
      firstName: firstName,
      lastName: lastName,
      role: role,
      profileImage: profileImage,
      isVerified: isVerified,
    );
  }

  // Getter pour obtenir le nom complet
  String get name => '$firstName $lastName';

  // Méthode toString pour le débogage
  @override
  String toString() {
    return 'UserModel(userId: $userId, phone: $phone, firstName: $firstName, lastName: $lastName, role: $role)';
  }
}
