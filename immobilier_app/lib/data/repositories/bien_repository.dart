import 'package:immobilier_app/core/services/api_service.dart';
import 'package:immobilier_app/core/services/storage_service.dart';
import 'package:immobilier_app/data/models/api_response.dart';
import 'package:immobilier_app/data/models/bien_model.dart';

class BienRepository {
  final ApiService _apiService;
  final StorageService _storageService;

  BienRepository({
    required ApiService apiService,
    required StorageService storageService,
  })  : _apiService = apiService,
        _storageService = storageService;

  Future<ApiResponse<List<BienModel>>> getBiens({
    int page = 1,
    int limit = 20,
    String? status,
    String? type,
    String? city,
  }) async {
    final queryParameters = {
      'page': page.toString(),
      'limit': limit.toString(),
      if (status != null) 'status': status,
      if (type != null) 'type': type,
      if (city != null) 'city': city,
    };

    final response = await _apiService.get<List<BienModel>>(
      '/biens',
      queryParameters: queryParameters,
      fromJson: (json) {
        if (json is List) {
          return (json as List)
              .map((item) => BienModel.fromJson(item as Map<String, dynamic>))
              .toList();
        }
        return [];
      },
    );

    if (response.success && response.data != null) {
      await _storageService.saveBiens(response.data!);
    }

    return response;
  }

  Future<ApiResponse<BienModel>> getBienById(String bienId) async {
    final response = await _apiService.get<BienModel>(
      '/biens/$bienId',
      fromJson: (json) => BienModel.fromJson(json),
    );

    if (response.success && response.data != null) {
      await _storageService.saveBien(response.data!);
    }

    return response;
  }

  Future<ApiResponse<BienModel>> createBien(BienModel bien) async {
    final response = await _apiService.post<BienModel>(
      '/biens',
      data: bien.toJson(),
      fromJson: (json) => BienModel.fromJson(json),
    );

    if (response.success && response.data != null) {
      await _storageService.saveBien(response.data!);
    }

    return response;
  }

  Future<ApiResponse<BienModel>> updateBien(
    String bienId,
    BienModel bien,
  ) async {
    final response = await _apiService.put<BienModel>(
      '/biens/$bienId',
      data: bien.toJson(),
      fromJson: (json) => BienModel.fromJson(json),
    );

    if (response.success && response.data != null) {
      await _storageService.saveBien(response.data!);
    }

    return response;
  }

  Future<ApiResponse<void>> deleteBien(String bienId) async {
    final response = await _apiService.delete<void>('/biens/$bienId');

    if (response.success) {
      await _storageService.deleteBien(bienId);
    }

    return response;
  }

  Future<ApiResponse<List<BienModel>>> searchBiens({
    required String query,
    int page = 1,
    int limit = 20,
  }) async {
    final queryParameters = {
      'q': query,
      'page': page.toString(),
      'limit': limit.toString(),
    };

    return await _apiService.get<List<BienModel>>(
      '/biens/search',
      queryParameters: queryParameters,
      fromJson: (json) {
        if (json is List) {
          return (json as List)
              .map((item) => BienModel.fromJson(item as Map<String, dynamic>))
              .toList();
        }
        return [];
      },
    );
  }

  Future<ApiResponse<List<BienModel>>> getBiensByOwner(
    String ownerId, {
    int page = 1,
    int limit = 20,
  }) async {
    final queryParameters = {
      'page': page.toString(),
      'limit': limit.toString(),
    };

    return await _apiService.get<List<BienModel>>(
      '/biens/owner/$ownerId',
      queryParameters: queryParameters,
      fromJson: (json) {
        if (json is List) {
          return (json as List)
              .map((item) => BienModel.fromJson(item as Map<String, dynamic>))
              .toList();
        }
        return [];
      },
    );
  }

  Future<ApiResponse<List<BienModel>>> getAvailableBiens({
    int page = 1,
    int limit = 20,
  }) async {
    return await getBiens(
      page: page,
      limit: limit,
      status: 'available',
    );
  }

  Future<ApiResponse<BienModel>> uploadBienImages(
    String bienId,
    List<String> imagePaths,
  ) async {
    // This would normally involve multipart upload
    // For simplicity, we'll simulate it
    final response = await _apiService.put<BienModel>(
      '/biens/$bienId/images',
      data: {'images': imagePaths},
      fromJson: (json) => BienModel.fromJson(json),
    );

    if (response.success && response.data != null) {
      await _storageService.saveBien(response.data!);
    }

    return response;
  }

  Future<ApiResponse<Map<String, dynamic>>> getBienStatistics() async {
    return await _apiService.get<Map<String, dynamic>>(
      '/biens/statistics',
      fromJson: (json) => json,
    );
  }

  Future<List<BienModel>> getLocalBiens() async {
    return await _storageService.getBiens();
  }

  Future<BienModel?> getLocalBien(String bienId) async {
    final biens = await _storageService.getBiens();
    try {
      return biens.firstWhere(
        (bien) => bien.bienId == bienId,
      );
    } catch (e) {
      return null;
    }
  }

  Future<void> syncLocalBiens() async {
    final response = await getBiens(page: 1, limit: 100);
    if (response.success && response.data != null) {
      await _storageService.saveBiens(response.data!);
    }
  }
}
