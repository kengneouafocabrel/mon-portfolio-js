// lib/core/services/auth_service.dart
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:immobilier_app/core/constants/app_constants.dart';
import 'package:immobilier_app/data/models/user_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  final Dio _dio = Dio(); // Client HTTP
  final SharedPreferences _prefs; // Stockage local

  // Constructeur
  AuthService(this._prefs) {
    // Configuration de Dio
    _dio.options.baseUrl = AppConstants.baseUrl;
    _dio.options.connectTimeout =
        Duration(milliseconds: AppConstants.apiTimeout);
    _dio.options.receiveTimeout =
        Duration(milliseconds: AppConstants.apiTimeout);

    // Intercepteur pour ajouter le token
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await getToken();
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        return handler.next(options);
      },
    ));
  }

  // Méthode pour envoyer une demande de code OTP
  Future<Map<String, dynamic>> requestOtp(String phoneNumber) async {
    try {
      // Construction de la requête
      final response = await _dio.post(
        '/auth/request-otp',
        data: {
          'phoneNumber': phoneNumber,
        },
      );

      // Vérification de la réponse
      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': response.data['message'],
          'otpId': response.data['otpId'],
        };
      } else {
        return {
          'success': false,
          'message': response.data['message'] ?? 'Erreur inconnue',
        };
      }
    } on DioException catch (e) {
      // Gestion des erreurs réseau
      if (e.response != null) {
        return {
          'success': false,
          'message': e.response?.data['message'] ?? AppConstants.networkError,
        };
      } else {
        return {
          'success': false,
          'message': e.message ?? AppConstants.networkError,
        };
      }
    } catch (e) {
      // Gestion des erreurs inattendues
      return {
        'success': false,
        'message': AppConstants.unknownError,
      };
    }
  }

  // Méthode pour vérifier le code OTP
  Future<Map<String, dynamic>> verifyOtp({
    required String phoneNumber,
    required String otp,
    required String otpId,
  }) async {
    try {
      // Envoi de la requête de vérification
      final response = await _dio.post(
        '/auth/verify-otp',
        data: {
          'phoneNumber': phoneNumber,
          'otp': otp,
          'otpId': otpId,
        },
      );

      // Vérification de la réponse
      if (response.statusCode == 200) {
        final data = response.data['data'];
        final token = data['token'];
        final user = UserModel.fromJson(data['user']);

        // Sauvegarde du token et des informations utilisateur
        await _saveAuthData(token, user);

        return {
          'success': true,
          'message': 'Connexion réussie',
          'token': token,
          'user': user,
        };
      } else {
        return {
          'success': false,
          'message': response.data['message'] ?? 'Erreur de vérification',
        };
      }
    } on DioException catch (e) {
      // Gestion des erreurs
      if (e.response != null) {
        return {
          'success': false,
          'message': e.response?.data['message'] ?? 'Erreur de vérification',
        };
      } else {
        return {
          'success': false,
          'message': e.message ?? AppConstants.networkError,
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': AppConstants.unknownError,
      };
    }
  }

  // Méthode pour sauvegarder les données d'authentification
  Future<void> _saveAuthData(String token, UserModel user) async {
    await _prefs.setString(AppConstants.authTokenKey, token);
    await _prefs.setString(AppConstants.userIdKey, user.userId);
    await _prefs.setString(AppConstants.userPhoneKey, user.phone);
    await _prefs.setString(AppConstants.userRoleKey, user.role);
    await _prefs.setString('user_data', jsonEncode(user.toJson()));
  }

  // Méthode pour récupérer le token
  Future<String?> getToken() async {
    return _prefs.getString(AppConstants.authTokenKey);
  }

  // Méthode pour récupérer l'utilisateur courant
  Future<UserModel?> getCurrentUser() async {
    final userData = _prefs.getString('user_data');
    if (userData != null) {
      return UserModel.fromJson(jsonDecode(userData));
    }
    return null;
  }

  // Méthode pour vérifier si l'utilisateur est connecté
  Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  // Méthode pour déconnecter l'utilisateur
  Future<void> logout() async {
    await _prefs.remove(AppConstants.authTokenKey);
    await _prefs.remove(AppConstants.userIdKey);
    await _prefs.remove(AppConstants.userPhoneKey);
    await _prefs.remove(AppConstants.userRoleKey);
    await _prefs.remove('user_data');
  }

  // Méthode pour rafraîchir le token
  Future<bool> refreshToken() async {
    try {
      final currentToken = await getToken();
      if (currentToken == null) return false;

      final response = await _dio.post(
        '/auth/refresh',
        data: {'token': currentToken},
      );

      if (response.statusCode == 200) {
        final newToken = response.data['token'];
        await _prefs.setString(AppConstants.authTokenKey, newToken);
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }
}
