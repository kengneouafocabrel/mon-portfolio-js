// lib/core/services/locator.dart
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:immobilier_app/core/services/auth_service.dart';
import 'package:immobilier_app/core/services/api_service.dart';
import 'package:immobilier_app/core/services/notification_service.dart';
import 'package:immobilier_app/core/services/storage_service.dart';
import 'package:immobilier_app/core/services/payment_service.dart';

final GetIt locator = GetIt.instance; // Instance du service locator

Future<void> setupLocator() async {
  // Initialisation de SharedPreferences
  final sharedPreferences = await SharedPreferences.getInstance();
  locator.registerSingleton<SharedPreferences>(sharedPreferences);

  // Services
  locator.registerSingleton<AuthService>(
    AuthService(locator<SharedPreferences>()),
  );

  locator.registerSingleton<ApiService>(
    ApiService(locator<SharedPreferences>()),
  );

  locator.registerSingleton<StorageService>(
    StorageService(),
  );

  locator.registerSingleton<NotificationService>(
    NotificationService(),
  );

  locator.registerSingleton<PaymentService>(
    PaymentService(),
  );

  // Initialisation des services en arrière-plan (non-bloquant)
  locator<StorageService>().initialize().catchError((error) {
    print('Storage initialization error: $error');
  });
}

// Fonctions d'aide pour accéder aux services
AuthService get authService => locator<AuthService>();
ApiService get apiService => locator<ApiService>();
NotificationService get notificationService => locator<NotificationService>();
StorageService get storageService => locator<StorageService>();
PaymentService get paymentService => locator<PaymentService>();
