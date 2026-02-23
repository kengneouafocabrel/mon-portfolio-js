import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:immobilier_app/core/constants/colors.dart';
import 'package:immobilier_app/core/router/app_router.dart';
import 'package:immobilier_app/core/services/locator.dart';
import 'package:immobilier_app/presentation/providers/theme_provider.dart';
import 'package:immobilier_app/presentation/providers/auth_provider.dart';
import 'package:immobilier_app/presentation/providers/bien_provider.dart';
import 'package:immobilier_app/presentation/providers/contrat_provider.dart';
import 'package:immobilier_app/presentation/providers/paiement_provider.dart';
import 'package:immobilier_app/presentation/providers/notification_provider.dart';
import 'package:immobilier_app/data/repositories/bien_repository.dart';
import 'package:immobilier_app/data/repositories/contrat_repository.dart';
import 'package:immobilier_app/data/repositories/paiement_repository.dart';
import 'package:provider/provider.dart';

void main() async {
  // Initialisation de Flutter
  WidgetsFlutterBinding.ensureInitialized();

  // Configuration du service locator
  await setupLocator();

  // Lancement de l'application
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  _MyAppState createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider(authService)),
        ChangeNotifierProvider(
          create: (_) => BienProvider(
            BienRepository(
              apiService: apiService,
              storageService: storageService,
            ),
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => ContratProvider(
            ContratRepository(
              apiService: apiService,
              storageService: storageService,
            ),
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => PaiementProvider(
            PaiementRepository(
              apiService: apiService,
              storageService: storageService,
            ),
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => NotificationProvider(),
        ),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return MaterialApp.router(
            title: 'Immobilier Pro',
            themeMode: themeProvider.themeMode,
            theme: ThemeData(
              fontFamily: 'Poppins',
              brightness: Brightness.light,
              colorScheme: ColorScheme.light(
                primary: AppColors.primaryColor,
                secondary: AppColors.secondaryColor,
                background: AppColors.background,
                surface: AppColors.cardBackground,
                error: AppColors.error,
              ),
              scaffoldBackgroundColor: AppColors.scaffoldBackground,
              appBarTheme: AppBarTheme(
                backgroundColor: AppColors.cardBackground,
                elevation: 1,
                centerTitle: true,
                titleTextStyle: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'Poppins',
                ),
                iconTheme: IconThemeData(color: AppColors.textPrimary),
              ),
              textTheme: TextTheme(
                displayLarge: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
                displayMedium: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
                displaySmall: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
                bodyLarge: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                  color: AppColors.textPrimary,
                ),
                bodyMedium: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: AppColors.textSecondary,
                ),
                bodySmall: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                  color: AppColors.textDisabled,
                ),
              ),
              inputDecorationTheme: InputDecorationTheme(
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: AppColors.gray300),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: AppColors.gray300),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: AppColors.primaryColor),
                ),
                errorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: AppColors.error),
                ),
                labelStyle: TextStyle(color: AppColors.textSecondary),
                hintStyle: TextStyle(color: AppColors.textDisabled),
              ),
              cardTheme: CardThemeData(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                color: AppColors.cardBackground,
              ),
              elevatedButtonTheme: ElevatedButtonThemeData(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryColor,
                  foregroundColor: Colors.white,
                  textStyle: const TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w600,
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 16,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
            darkTheme: ThemeData(
              fontFamily: 'Poppins',
              brightness: Brightness.dark,
              colorScheme: ColorScheme.dark(
                primary: AppColors.primaryColor,
                secondary: AppColors.secondaryColor,
              ),
            ),

            // Configuration de la localisation
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: const [
              Locale('fr', 'FR'),
              Locale('en', 'US'),
            ],
            locale: const Locale('fr', 'FR'),

            // Configuration du routeur
            routerConfig: AppRouter.router,

            // Configuration du débogage
            debugShowCheckedModeBanner: false,
          );
        },
      ),
    );
  }
}
