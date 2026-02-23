import 'package:dio/dio.dart';
import 'package:immobilier_app/core/constants/app_constants.dart';
import 'package:immobilier_app/data/models/api_response.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  final Dio _dio;
  final SharedPreferences _prefs;

  ApiService(this._prefs)
      : _dio = Dio(
          BaseOptions(
            baseUrl: AppConstants.baseUrl,
            connectTimeout: const Duration(seconds: 30),
            receiveTimeout: const Duration(seconds: 30),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
          ),
        ) {
    _setupInterceptors();
  }

  void _setupInterceptors() {
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = _prefs.getString(AppConstants.authTokenKey);
        if (token != null && token.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        return handler.next(options);
      },
      onError: (error, handler) async {
        if (error.response?.statusCode == 401) {
          // Token expired, try to refresh
          final refreshToken = _prefs.getString('refresh_token');
          if (refreshToken != null) {
            try {
              final response = await _dio.post(
                '/auth/refresh',
                data: {'refreshToken': refreshToken},
              );
              final newToken = response.data['token'];
              await _prefs.setString(AppConstants.authTokenKey, newToken);

              // Retry the original request
              error.requestOptions.headers['Authorization'] =
                  'Bearer $newToken';
              final retryResponse = await _dio.fetch(error.requestOptions);
              return handler.resolve(retryResponse);
            } catch (e) {
              // Refresh failed, logout user
              await _prefs.remove(AppConstants.authTokenKey);
              await _prefs.remove('refresh_token');
            }
          }
        }
        return handler.next(error);
      },
    ));
  }

  Future<ApiResponse<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    T Function(Map<String, dynamic>)? fromJson,
  }) async {
    try {
      final response = await _dio.get(
        path,
        queryParameters: queryParameters,
      );
      return _parseResponse<T>(response, fromJson);
    } on DioException catch (e) {
      return _handleError<T>(e);
    }
  }

  Future<ApiResponse<T>> post<T>(
    String path, {
    dynamic data,
    T Function(Map<String, dynamic>)? fromJson,
  }) async {
    try {
      final response = await _dio.post(path, data: data);
      return _parseResponse<T>(response, fromJson);
    } on DioException catch (e) {
      return _handleError<T>(e);
    }
  }

  Future<ApiResponse<T>> put<T>(
    String path, {
    dynamic data,
    T Function(Map<String, dynamic>)? fromJson,
  }) async {
    try {
      final response = await _dio.put(path, data: data);
      return _parseResponse<T>(response, fromJson);
    } on DioException catch (e) {
      return _handleError<T>(e);
    }
  }

  Future<ApiResponse<T>> delete<T>(
    String path, {
    T Function(Map<String, dynamic>)? fromJson,
  }) async {
    try {
      final response = await _dio.delete(path);
      return _parseResponse<T>(response, fromJson);
    } on DioException catch (e) {
      return _handleError<T>(e);
    }
  }

  Future<Response> uploadFile(
    String path,
    String filePath,
    String fieldName,
  ) async {
    final formData = FormData.fromMap({
      fieldName: await MultipartFile.fromFile(filePath),
    });

    return await _dio.post(
      path,
      data: formData,
      options: Options(
        contentType: 'multipart/form-data',
      ),
    );
  }

  ApiResponse<T> _parseResponse<T>(
    Response response,
    T Function(Map<String, dynamic>)? fromJson,
  ) {
    if (response.statusCode == 200 || response.statusCode == 201) {
      final data = response.data;
      if (fromJson != null && data['data'] != null) {
        return ApiResponse.successResponse(
          message: data['message'] ?? 'Success',
          data: fromJson(data['data']),
        );
      }
      return ApiResponse.successResponse(
        message: data['message'] ?? 'Success',
        data: data['data'] as T,
      );
    }
    return ApiResponse.errorResponse<T>(
      message: response.data['message'] ?? 'Error occurred',
    );
  }

  ApiResponse<T> _handleError<T>(DioException e) {
    if (e.response != null) {
      final responseData = e.response!.data;
      return ApiResponse.errorResponse<T>(
        message: responseData['message'] ?? 'Server error',
        errors: responseData['errors'] is List
            ? List<String>.from(responseData['errors'])
            : null,
      );
    } else {
      return ApiResponse.errorResponse<T>(
        message: e.message ?? 'Network error',
      );
    }
  }

  void updateBaseUrl(String newBaseUrl) {
    _dio.options.baseUrl = newBaseUrl;
  }
}
