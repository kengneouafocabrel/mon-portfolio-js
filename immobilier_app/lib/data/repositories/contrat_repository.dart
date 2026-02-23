import 'package:immobilier_app/core/services/api_service.dart';
import 'package:immobilier_app/core/services/storage_service.dart';
import 'package:immobilier_app/data/models/api_response.dart';
import 'package:immobilier_app/data/models/contrat_model.dart';

class ContratRepository {
  final ApiService _apiService;
  final StorageService _storageService;

  ContratRepository({
    required ApiService apiService,
    required StorageService storageService,
  })  : _apiService = apiService,
        _storageService = storageService;

  Future<ApiResponse<List<ContratModel>>> getContrats({
    int page = 1,
    int limit = 20,
    String? status,
    String? userId,
    String? role,
  }) async {
    final queryParameters = {
      'page': page.toString(),
      'limit': limit.toString(),
      if (status != null) 'status': status,
      if (userId != null) 'userId': userId,
      if (role != null) 'role': role,
    };

    final response = await _apiService.get<List<ContratModel>>(
      '/contrats',
      queryParameters: queryParameters,
      fromJson: (json) {
        if (json is List) {
          return (json as List)
              .map(
                  (item) => ContratModel.fromJson(item as Map<String, dynamic>))
              .toList();
        }
        return [];
      },
    );

    if (response.success && response.data != null) {
      await _storageService.saveContrats(response.data!);
    }

    return response;
  }

  Future<ApiResponse<ContratModel>> getContratById(String contratId) async {
    final response = await _apiService.get<ContratModel>(
      '/contrats/$contratId',
      fromJson: ContratModel.fromJson,
    );

    return response;
  }

  Future<ApiResponse<ContratModel>> createContrat(ContratModel contrat) async {
    final response = await _apiService.post<ContratModel>(
      '/contrats',
      data: contrat.toJson(),
      fromJson: ContratModel.fromJson,
    );

    if (response.success && response.data != null) {
      await _storageService.saveContrats([response.data!]);
    }

    return response;
  }

  Future<ApiResponse<ContratModel>> updateContrat(
    String contratId,
    ContratModel contrat,
  ) async {
    final response = await _apiService.put<ContratModel>(
      '/contrats/$contratId',
      data: contrat.toJson(),
      fromJson: ContratModel.fromJson,
    );

    if (response.success && response.data != null) {
      await _storageService.saveContrats([response.data!]);
    }

    return response;
  }

  Future<ApiResponse<ContratModel>> renewContrat(
    String contratId,
    DateTime newEndDate,
    double? newRentAmount,
  ) async {
    final response = await _apiService.post<ContratModel>(
      '/contrats/$contratId/renew',
      data: {
        'newEndDate': newEndDate.toIso8601String(),
        if (newRentAmount != null) 'newRentAmount': newRentAmount,
      },
      fromJson: ContratModel.fromJson,
    );

    if (response.success && response.data != null) {
      await _storageService.saveContrats([response.data!]);
    }

    return response;
  }

  Future<ApiResponse<ContratModel>> terminateContrat(
    String contratId,
    String reason,
    DateTime terminationDate,
  ) async {
    final response = await _apiService.post<ContratModel>(
      '/contrats/$contratId/terminate',
      data: {
        'reason': reason,
        'terminationDate': terminationDate.toIso8601String(),
      },
      fromJson: ContratModel.fromJson,
    );

    if (response.success && response.data != null) {
      await _storageService.saveContrats([response.data!]);
    }

    return response;
  }

  Future<ApiResponse<List<ContratModel>>> getExpiringContrats({
    int days = 30,
    int page = 1,
    int limit = 20,
  }) async {
    final queryParameters = {
      'days': days.toString(),
      'page': page.toString(),
      'limit': limit.toString(),
    };

    return await _apiService.get<List<ContratModel>>(
      '/contrats/expiring',
      queryParameters: queryParameters,
      fromJson: (json) {
        if (json is List) {
          return (json as List)
              .map(
                  (item) => ContratModel.fromJson(item as Map<String, dynamic>))
              .toList();
        }
        return [];
      },
    );
  }

  Future<ApiResponse<List<ContratModel>>> getContratsByBien(
    String bienId, {
    int page = 1,
    int limit = 20,
  }) async {
    final queryParameters = {
      'page': page.toString(),
      'limit': limit.toString(),
    };

    return await _apiService.get<List<ContratModel>>(
      '/contrats/bien/$bienId',
      queryParameters: queryParameters,
      fromJson: (json) {
        if (json is List) {
          return (json as List)
              .map(
                  (item) => ContratModel.fromJson(item as Map<String, dynamic>))
              .toList();
        }
        return [];
      },
    );
  }

  Future<ApiResponse<List<ContratModel>>> getContratsByTenant(
    String tenantId, {
    int page = 1,
    int limit = 20,
  }) async {
    final queryParameters = {
      'page': page.toString(),
      'limit': limit.toString(),
    };

    return await _apiService.get<List<ContratModel>>(
      '/contrats/tenant/$tenantId',
      queryParameters: queryParameters,
      fromJson: (json) {
        if (json is List) {
          return (json as List)
              .map(
                  (item) => ContratModel.fromJson(item as Map<String, dynamic>))
              .toList();
        }
        return [];
      },
    );
  }

  Future<ApiResponse<Map<String, dynamic>>> generateContratPDF(
    String contratId,
  ) async {
    return await _apiService.get<Map<String, dynamic>>(
      '/contrats/$contratId/pdf',
      fromJson: (json) => json,
    );
  }

  Future<ApiResponse<Map<String, dynamic>>> getContratStatistics() async {
    return await _apiService.get<Map<String, dynamic>>(
      '/contrats/statistics',
      fromJson: (json) => json,
    );
  }

  Future<ApiResponse<void>> sendContratForSignature(
    String contratId,
    List<String> recipientEmails,
  ) async {
    return await _apiService.post<void>(
      '/contrats/$contratId/send-for-signature',
      data: {'recipientEmails': recipientEmails},
    );
  }

  Future<ApiResponse<ContratModel>> signContrat(
    String contratId,
    String signatureData,
  ) async {
    final response = await _apiService.post<ContratModel>(
      '/contrats/$contratId/sign',
      data: {'signature': signatureData},
      fromJson: ContratModel.fromJson,
    );

    if (response.success && response.data != null) {
      await _storageService.saveContrats([response.data!]);
    }

    return response;
  }

  Future<List<ContratModel>> getLocalContrats() async {
    return await _storageService.getContrats();
  }

  Future<List<ContratModel>> getLocalActiveContrats() async {
    final contrats = await _storageService.getContrats();
    return contrats.where((contrat) => contrat.isActive).toList();
  }

  Future<void> syncLocalContrats() async {
    final response = await getContrats(page: 1, limit: 100);
    if (response.success && response.data != null) {
      await _storageService.saveContrats(response.data!);
    }
  }
}
