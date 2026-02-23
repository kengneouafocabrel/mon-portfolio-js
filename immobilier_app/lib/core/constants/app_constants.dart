// lib/core/constants/app_constants.dart
class AppConstants {
  // Configuration de l'application
  static const String appName = 'Immobilier Pro';
  static const String appVersion = '1.0.0';

  // Configuration API
  static const String baseUrl =
      'http://localhost:8080/api'; // URL du backend Spring Boot
  static const int apiTimeout = 30000; // 30 secondes

  // Configuration de localisation
  static const String defaultLocale = 'fr';
  static const List<String> supportedLocales = ['fr', 'en'];

  // Configuration de stockage
  static const String authTokenKey = 'auth_token';
  static const String userIdKey = 'user_id';
  static const String userPhoneKey = 'user_phone';
  static const String userRoleKey = 'user_role';

  // Configuration des notifications
  static const String notificationChannelId = 'immobilier_channel';
  static const String notificationChannelName = 'Immobilier Notifications';
  static const String notificationChannelDescription =
      'Notifications pour paiements et contrats';

  // Constantes de pagination
  static const int itemsPerPage = 10;
  static const int defaultPage = 1;

  // Formats de date
  static const String dateFormat = 'dd/MM/yyyy';
  static const String dateTimeFormat = 'dd/MM/yyyy HH:mm';
  static const String apiDateFormat = 'yyyy-MM-dd';

  // Messages d'erreur
  static const String networkError = 'Erreur de connexion';
  static const String serverError = 'Erreur du serveur';
  static const String unauthorizedError = 'Accès non autorisé';
  static const String notFoundError = 'Ressource non trouvée';
  static const String unknownError = 'Erreur inconnue';
}
