// lib/core/constants/api_constants.dart
import 'package:flutter/foundation.dart';

class ApiConstants {
  // Base URL selon l'environnement
  static String get baseUrl {
    if (kReleaseMode) {
      // Mode production
      return 'https://votre-domaine.com/api';
    } else if (kProfileMode) {
      // Mode profile
      return 'https://votre-domaine-staging.com/api';
    } else {
      // Mode développement (localhost)
      return 'http://10.0.2.2:8080/api'; // Pour émulateur Android
      // return 'http://localhost:8080/api'; // Pour iOS simulator
      // return 'http://192.168.1.x:8080/api'; // Pour appareil physique (remplacez par votre IP)
    }
  }

  // Timeouts
  static const int connectionTimeout = 30000; // 30 secondes
  static const int receiveTimeout = 30000;    // 30 secondes

  // Headers
  static const String contentType = 'application/json';
  static const String accept = 'application/json';

  // Endpoints
  static const String auth = '/auth';
  static const String requestOtp = '/auth/request-otp';
  static const String verifyOtp = '/auth/verify-otp';
  static const String refreshToken = '/auth/refresh-token';
  static const String register = '/auth/register';
  static const String logout = '/auth/logout';
  static const String me = '/auth/me';

  static const String biens = '/biens';
  static const String biensDisponibles = '/biens/disponibles';
  static const String biensSearch = '/biens/search';
  static const String biensStatistiques = '/biens/statistiques';

  static const String contrats = '/contrats';
  static const String contratsActifs = '/contrats/actifs';
  static const String contratsExpirant = '/contrats/expirant';
  static const String contratsRenouveler = '/renouveler';
  static const String contratsResilier = '/resilier';

  static const String paiements = '/paiements';
  static const String paiementsEnRetard = '/paiements/retard';
  static const String paiementsPeriode = '/paiements/periode';
  static const String paiementsStatistiques = '/paiements/statistiques';
  static const String paiementsValider = '/valider';
  static const String paiementsAnnuler = '/annuler';

  static const String documents = '/documents';
  static const String documentsContrat = '/contrat';
  static const String documentsQuittance = '/quittance';

  static const String users = '/users';

  // Méthodes pour obtenir l'URL complète
  static String getBienUrl(String bienId) => '$biens/$bienId';
  static String getContratUrl(String contratId) => '$contrats/$contratId';
  static String getPaiementUrl(String paiementId) => '$paiements/$paiementId';
  static String getUserUrl(String userId) => '$users/$userId';
  static String getDocumentUrl(String documentId) => '$documents/$documentId';
  
  static String getContratsByBienUrl(String bienId) => '$contrats/bien/$bienId';
  static String getContratsByLocataireUrl(String locataireId) => '$contrats/locataire/$locataireId';
  static String getPaiementsByContratUrl(String contratId) => '$paiements/contrat/$contratId';
  static String getPaiementsByLocataireUrl(String locataireId) => '$paiements/locataire/$locataireId';
  static String getBiensByProprietaireUrl(String proprietaireId) => '$biens/proprietaire/$proprietaireId';
}