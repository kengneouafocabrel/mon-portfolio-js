import 'package:immobilier_app/data/repositories/auth_repository.dart';
import 'package:immobilier_app/data/models/api_response.dart';
import 'package:immobilier_app/data/models/user_model.dart';

class AuthUseCases {
  final AuthRepository _authRepository;

  AuthUseCases(this._authRepository);

  Future<ApiResponse<Map<String, dynamic>>> requestOtp(String phoneNumber) {
    return _authRepository.requestOtp(phoneNumber);
  }

  Future<ApiResponse<Map<String, dynamic>>> verifyOtp({
    required String phoneNumber,
    required String otp,
    required String otpId,
  }) {
    return _authRepository.verifyOtp(
      phoneNumber: phoneNumber,
      otp: otp,
      otpId: otpId,
    );
  }

  Future<ApiResponse<UserModel>> register({
    required String phoneNumber,
    required String firstName,
    required String lastName,
    required String email,
    required String role,
    String? profileImage,
  }) {
    return _authRepository.register(
      phoneNumber: phoneNumber,
      firstName: firstName,
      lastName: lastName,
      email: email,
      role: role,
      profileImage: profileImage,
    );
  }

  Future<ApiResponse<UserModel>> updateProfile(UserModel user) {
    return _authRepository.updateProfile(user);
  }

  Future<ApiResponse<void>> logout() {
    return _authRepository.logout();
  }

  Future<ApiResponse<UserModel>> getProfile() {
    return _authRepository.getProfile();
  }

  Future<ApiResponse<void>> changePassword({
    required String currentPassword,
    required String newPassword,
  }) {
    return _authRepository.changePassword(
      currentPassword: currentPassword,
      newPassword: newPassword,
    );
  }

  Future<ApiResponse<void>> requestPasswordReset(String email) {
    return _authRepository.requestPasswordReset(email);
  }

  Future<ApiResponse<void>> resetPassword({
    required String token,
    required String newPassword,
  }) {
    return _authRepository.resetPassword(
      token: token,
      newPassword: newPassword,
    );
  }

  Future<bool> isAuthenticated() {
    return _authRepository.isAuthenticated();
  }

  Future<UserModel?> getCurrentUser() {
    return _authRepository.getCurrentUser();
  }

  Future<void> updateLocalUser(UserModel user) {
    return _authRepository.updateLocalUser(user);
  }

  Future<ApiResponse<List<UserModel>>> getUsers({
    int page = 1,
    int limit = 20,
    String? role,
  }) {
    return _authRepository.getUsers(
      page: page,
      limit: limit,
      role: role,
    );
  }

  Future<ApiResponse<UserModel>> updateUserRole({
    required String userId,
    required String role,
  }) {
    return _authRepository.updateUserRole(
      userId: userId,
      role: role,
    );
  }
}
