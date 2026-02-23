import 'package:immobilier_app/core/services/api_service.dart';
import 'package:immobilier_app/core/services/storage_service.dart';
import 'package:immobilier_app/data/models/api_response.dart';
import 'package:immobilier_app/data/models/user_model.dart';

class AuthRepository {
  final ApiService _apiService;
  final StorageService _storageService;

  AuthRepository({
    required ApiService apiService,
    required StorageService storageService,
  })  : _apiService = apiService,
        _storageService = storageService;

  Future<ApiResponse<Map<String, dynamic>>> requestOtp(
    String phoneNumber,
  ) async {
    return await _apiService.post<Map<String, dynamic>>(
      '/auth/request-otp',
      data: {'phoneNumber': phoneNumber},
      fromJson: (json) => json,
    );
  }

  Future<ApiResponse<Map<String, dynamic>>> verifyOtp({
    required String phoneNumber,
    required String otp,
    required String otpId,
  }) async {
    final response = await _apiService.post<Map<String, dynamic>>(
      '/auth/verify-otp',
      data: {
        'phoneNumber': phoneNumber,
        'otp': otp,
        'otpId': otpId,
      },
      fromJson: (json) => json,
    );

    if (response.success && response.data != null) {
      final userData = response.data!['user'];
      final token = response.data!['token'];

      final user = UserModel.fromJson(userData);
      await _storageService.saveUser(user);

      // Store token in secure storage
      await _storageService.saveSetting('auth_token', token);
      if (response.data!.containsKey('refreshToken')) {
        await _storageService.saveSetting(
          'refresh_token',
          response.data!['refreshToken'],
        );
      }
    }

    return response;
  }

  Future<ApiResponse<UserModel>> register({
    required String phoneNumber,
    required String firstName,
    required String lastName,
    required String email,
    required String role,
    String? profileImage,
  }) async {
    final response = await _apiService.post<UserModel>(
      '/auth/register',
      data: {
        'phoneNumber': phoneNumber,
        'firstName': firstName,
        'lastName': lastName,
        'email': email,
        'role': role,
        'profileImage': profileImage,
      },
      fromJson: UserModel.fromJson,
    );

    if (response.success && response.data != null) {
      await _storageService.saveUser(response.data!);
    }

    return response;
  }

  Future<ApiResponse<UserModel>> updateProfile(
    UserModel user,
  ) async {
    final response = await _apiService.put<UserModel>(
      '/auth/profile',
      data: user.toJson(),
      fromJson: UserModel.fromJson,
    );

    if (response.success && response.data != null) {
      await _storageService.saveUser(response.data!);
    }

    return response;
  }

  Future<ApiResponse<void>> logout() async {
    try {
      await _apiService.post<void>(
        '/auth/logout',
        data: {},
      );

      await _storageService.clearUser();
      await _storageService.saveSetting('auth_token', null);
      await _storageService.saveSetting('refresh_token', null);

      return ApiResponse.successResponse(
        message: 'Déconnexion réussie',
        data: null,
      );
    } catch (e) {
      // Even if API call fails, clear local data
      await _storageService.clearUser();
      await _storageService.saveSetting('auth_token', null);
      await _storageService.saveSetting('refresh_token', null);

      return ApiResponse.errorResponse(
        message: 'Déconnexion locale effectuée',
      );
    }
  }

  Future<ApiResponse<UserModel>> getProfile() async {
    final response = await _apiService.get<UserModel>(
      '/auth/profile',
      fromJson: UserModel.fromJson,
    );

    if (response.success && response.data != null) {
      await _storageService.saveUser(response.data!);
    }

    return response;
  }

  Future<ApiResponse<void>> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    return await _apiService.post<void>(
      '/auth/change-password',
      data: {
        'currentPassword': currentPassword,
        'newPassword': newPassword,
      },
    );
  }

  Future<ApiResponse<void>> requestPasswordReset(String email) async {
    return await _apiService.post<void>(
      '/auth/request-password-reset',
      data: {'email': email},
    );
  }

  Future<ApiResponse<void>> resetPassword({
    required String token,
    required String newPassword,
  }) async {
    return await _apiService.post<void>(
      '/auth/reset-password',
      data: {
        'token': token,
        'newPassword': newPassword,
      },
    );
  }

  Future<bool> isAuthenticated() async {
    final token = await _storageService.getSetting('auth_token');
    return token != null && token is String && token.isNotEmpty;
  }

  Future<UserModel?> getCurrentUser() async {
    return await _storageService.getUser();
  }

  Future<void> updateLocalUser(UserModel user) async {
    await _storageService.saveUser(user);
  }

  Future<ApiResponse<List<UserModel>>> getUsers({
    int page = 1,
    int limit = 20,
    String? role,
  }) async {
    final queryParameters = {
      'page': page.toString(),
      'limit': limit.toString(),
      if (role != null) 'role': role,
    };

    return await _apiService.get<List<UserModel>>(
      '/auth/users',
      queryParameters: queryParameters,
      fromJson: (json) {
        if (json is List) {
          return (json as List)
              .map((item) => UserModel.fromJson(item as Map<String, dynamic>))
              .toList();
        }
        return [];
      },
    );
  }

  Future<ApiResponse<UserModel>> updateUserRole({
    required String userId,
    required String role,
  }) async {
    return await _apiService.put<UserModel>(
      '/auth/users/$userId/role',
      data: {'role': role},
      fromJson: UserModel.fromJson,
    );
  }
}
