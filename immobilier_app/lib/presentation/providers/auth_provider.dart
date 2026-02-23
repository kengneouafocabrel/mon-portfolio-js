// lib/presentation/providers/auth_provider.dart
import 'package:flutter/material.dart';
import 'package:immobilier_app/core/services/auth_service.dart';
import 'package:immobilier_app/data/models/user_model.dart';

class AuthProvider with ChangeNotifier {
  final AuthService _authService; // Service d'authentification
  UserModel? _currentUser; // Utilisateur actuel
  bool _isLoading = false; // État de chargement
  String? _errorMessage; // Message d'erreur

  // Constructeur
  AuthProvider(this._authService);

  // Getters
  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isLoggedIn => _currentUser != null;

  // Initialisation
  Future<void> initialize() async {
    try {
      final user = await _authService.getCurrentUser();
      if (user != null) {
        _currentUser = user;
        notifyListeners();
      }
    } catch (e) {
      _errorMessage = 'Erreur lors de l\'initialisation';
      notifyListeners();
    }
  }

  // Demande de code OTP
  Future<Map<String, dynamic>> requestOtp(String phoneNumber) async {
    _setLoading(true);
    _errorMessage = null;

    try {
      final result = await _authService.requestOtp(phoneNumber);
      _setLoading(false);
      return result;
    } catch (e) {
      _setLoading(false);
      _errorMessage = 'Erreur lors de la demande de code';
      notifyListeners();
      return {
        'success': false,
        'message': _errorMessage!,
      };
    }
  }

  // Vérification du code OTP
  Future<Map<String, dynamic>> verifyOtp({
    required String phoneNumber,
    required String otp,
    required String otpId,
  }) async {
    _setLoading(true);
    _errorMessage = null;

    try {
      final result = await _authService.verifyOtp(
        phoneNumber: phoneNumber,
        otp: otp,
        otpId: otpId,
      );

      if (result['success'] == true) {
        _currentUser = result['user'];
        notifyListeners();
      }

      _setLoading(false);
      return result;
    } catch (e) {
      _setLoading(false);
      _errorMessage = 'Erreur lors de la vérification';
      notifyListeners();
      return {
        'success': false,
        'message': _errorMessage!,
      };
    }
  }

  // Déconnexion
  Future<void> logout() async {
    try {
      await _authService.logout();
      _currentUser = null;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Erreur lors de la déconnexion';
      notifyListeners();
    }
  }

  // Rafraîchissement du token
  Future<bool> refreshToken() async {
    try {
      return await _authService.refreshToken();
    } catch (e) {
      _errorMessage = 'Erreur lors du rafraîchissement';
      notifyListeners();
      return false;
    }
  }

  // Mise à jour du profil
  Future<bool> updateProfile({
    String? name,
    String? email,
    String? phone,
  }) async {
    _setLoading(true);
    try {
      // Ici, vous appelleriez votre API pour mettre à jour le profil
      await Future.delayed(const Duration(seconds: 1)); // Simulation

      if (_currentUser != null) {
        _currentUser = _currentUser!.copyWith(
          firstName: name?.split(' ').first,
          lastName:
              name?.split(' ').length != null && name!.split(' ').length > 1
                  ? name.split(' ').sublist(1).join(' ')
                  : null,
          email: email,
          phone: phone,
        );
      }
      notifyListeners();
      _setLoading(false);
      return true;
    } catch (e) {
      _setLoading(false);
      _errorMessage = 'Erreur lors de la mise à jour du profil';
      notifyListeners();
      return false;
    }
  }

  // Inscription
  Future<bool> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    _setLoading(true);
    _errorMessage = null;

    try {
      // Call API to register user
      await Future.delayed(const Duration(seconds: 1)); // Simulation

      _setLoading(false);
      return true;
    } catch (e) {
      _setLoading(false);
      _errorMessage = 'Erreur lors de l\'inscription';
      notifyListeners();
      return false;
    }
  }

  // Error getter
  String? get error => _errorMessage;

  // Effacer les erreurs
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // Méthode privée pour gérer le chargement
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  // Méthode pour simuler la connexion (développement)
  Future<void> mockLogin() async {
    _setLoading(true);
    await Future.delayed(const Duration(seconds: 1));

    _currentUser = UserModel(
      userId: 'mock-user-123',
      phone: '+33612345678',
      firstName: 'Jean',
      lastName: 'Dupont',
      role: 'owner',
      isVerified: true,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    _setLoading(false);
    notifyListeners();
  }
}
