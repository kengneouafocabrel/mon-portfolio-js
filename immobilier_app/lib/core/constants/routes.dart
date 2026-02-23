// lib/core/constants/routes.dart
class AppRoutes {
  // Routes d'authentification
  static const String login = '/login';
  static const String verifyCode = '/verify-code';
  static const String register = '/register';

  // Routes principales
  static const String main = '/';
  static const String dashboard = '/dashboard';
  static const String home = '/home';

  // Routes des biens
  static const String biens = '/biens';
  static const String bienDetail = '/bien/:id';
  static const String addBien = '/bien/add';
  static const String editBien = '/bien/edit/:id';

  // Routes des contrats
  static const String contrats = '/contrats';
  static const String contratDetail = '/contrat/:id';
  static const String addContrat = '/contrat/add';
  static const String renewContrat = '/contrat/renew/:id';

  // Routes des paiements
  static const String paiements = '/paiements';
  static const String paiementDetail = '/paiement/:id';
  static const String addPaiement = '/paiement/add';
  static const String paymentMethod = '/payment/method';

  // Routes des documents
  static const String documents = '/documents';
  static const String viewDocument = '/document/:id';
  static const String generateDocument = '/document/generate';

  // Routes des notifications
  static const String notifications = '/notifications';
  static const String notificationDetail = '/notification/:id';

  // Routes du profil
  static const String profile = '/profile';
  static const String editProfile = '/profile/edit';
  static const String settings = '/settings';

  // Méthode pour obtenir le chemin avec paramètres
  static String getBienDetail(String id) => bienDetail.replaceFirst(':id', id);
  static String getContratDetail(String id) =>
      contratDetail.replaceFirst(':id', id);
  static String getPaiementDetail(String id) =>
      paiementDetail.replaceFirst(':id', id);
  static String getEditBien(String id) => editBien.replaceFirst(':id', id);
  static String getRenewContrat(String id) =>
      renewContrat.replaceFirst(':id', id);
  static String getViewDocument(String id) =>
      viewDocument.replaceFirst(':id', id);
  static String getNotificationDetail(String id) =>
      notificationDetail.replaceFirst(':id', id);
}
