// lib/core/services/api_client.dart
import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import 'package:flutter/foundation.dart';

class ApiClient {
  static final ApiClient _instance = ApiClient._internal();
  factory ApiClient() => _instance;
  ApiClient._internal();

  late Dio dio;
  final Connectivity _connectivity = Connectivity();

  Future<void> init() async {
    // Charger les variables d'environnement
    await dotenv.load();

    final baseUrl = dotenv.env['API_BASE_URL'] ?? 'http://10.0.2.2:8080/api';
    
    dio = Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: Duration(milliseconds: 30000),
      receiveTimeout: Duration(milliseconds: 30000),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ));

    // Ajouter les intercepteurs
    dio.interceptors.addAll([
      _ConnectivityInterceptor(_connectivity),
      _AuthInterceptor(),
      if (kDebugMode) PrettyDioLogger(
        requestHeader: true,
        requestBody: true,
        responseHeader: true,
        responseBody: true,
        error: true,
        compact: false,
        maxWidth: 90,
      ),
      _ErrorInterceptor(),
    ]);
  }

  // Méthodes pour obtenir l'URL selon l'environnement
  static String getBaseUrl() {
    if (kReleaseMode) {
      return 'https://api.immobilier-pro.com/api';
    } else if (kProfileMode) {
      return 'https://staging.immobilier-pro.com/api';
    } else {
      // Pour l'émulateur Android
      return 'http://10.0.2.2:8080/api';
      // Pour iOS simulator
      // return 'http://localhost:8080/api';
      // Pour appareil physique
      // return 'http://192.168.1.100:8080/api';
    }
  }
}

// Intercepteur pour vérifier la connexion
class _ConnectivityInterceptor extends Interceptor {
  final Connectivity connectivity;

  _ConnectivityInterceptor(this.connectivity);

  @override
  Future<void> onRequest(
      RequestOptions options, RequestInterceptorHandler handler) async {
    var connectivityResult = await connectivity.checkConnectivity();
    if (connectivityResult == ConnectivityResult.none) {
      return handler.reject(
        DioException(
          requestOptions: options,
          error: 'Pas de connexion internet',
          type: DioExceptionType.connectionError,
        ),
      );
    }
    return handler.next(options);
  }
}

// Intercepteur pour ajouter le token JWT
class _AuthInterceptor extends Interceptor {
  @override
  Future<void> onRequest(
      RequestOptions options, RequestInterceptorHandler handler) async {
    // Récupérer le token depuis SharedPreferences
    // final token = await StorageService().getToken();
    // if (token != null) {
    //   options.headers['Authorization'] = 'Bearer $token';
    // }
    return handler.next(options);
  }
}

// Intercepteur pour gérer les erreurs
class _ErrorInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    String errorMessage = 'Une erreur est survenue';
    
    switch (err.type) {
      case DioExceptionType.connectionTimeout:
        errorMessage = 'Délai de connexion dépassé';
        break;
      case DioExceptionType.receiveTimeout:
        errorMessage = 'Délai de réception dépassé';
        break;
      case DioExceptionType.connectionError:
        errorMessage = 'Erreur de connexion';
        break;
      case DioExceptionType.badResponse:
        switch (err.response?.statusCode) {
          case 400:
            errorMessage = 'Requête invalide';
            break;
          case 401:
            errorMessage = 'Non authentifié';
            break;
          case 403:
            errorMessage = 'Accès interdit';
            break;
          case 404:
            errorMessage = 'Ressource non trouvée';
            break;
          case 500:
            errorMessage = 'Erreur serveur';
            break;
        }
        break;
      default:
        errorMessage = err.message ?? errorMessage;
    }
    
    err.error = errorMessage;
    return handler.next(err);
  }
}