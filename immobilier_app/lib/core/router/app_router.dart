import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:immobilier_app/core/constants/routes.dart';
import 'package:immobilier_app/presentation/pages/auth/login_page.dart';
import 'package:immobilier_app/presentation/pages/auth/verify_code_page.dart';
import 'package:immobilier_app/presentation/pages/auth/register_page.dart';
import 'package:immobilier_app/presentation/pages/dashboard/main_screen.dart';
import 'package:immobilier_app/presentation/pages/biens/biens_page.dart';
import 'package:immobilier_app/presentation/pages/biens/bien_detail_page.dart';
import 'package:immobilier_app/presentation/pages/biens/add_bien_page.dart';
import 'package:immobilier_app/presentation/pages/biens/edit_bien_page.dart';
import 'package:immobilier_app/presentation/pages/contrats/contrats_page.dart';
import 'package:immobilier_app/presentation/pages/contrats/contrat_detail_page.dart';
import 'package:immobilier_app/presentation/pages/contrats/add_contrat_page.dart';
import 'package:immobilier_app/presentation/pages/contrats/renew_contrat_page.dart';
import 'package:immobilier_app/presentation/pages/paiements/paiements_page.dart';
import 'package:immobilier_app/presentation/pages/paiements/paiement_detail_page.dart';
import 'package:immobilier_app/presentation/pages/paiements/add_paiement_page.dart';
import 'package:immobilier_app/presentation/pages/paiements/payment_method_page.dart';
import 'package:immobilier_app/presentation/pages/documents/documents_page.dart';
import 'package:immobilier_app/presentation/pages/documents/view_document_page.dart';
import 'package:immobilier_app/presentation/pages/documents/generate_document_page.dart';
import 'package:immobilier_app/presentation/pages/notifications/notifications_page.dart';
import 'package:immobilier_app/presentation/pages/notifications/notification_detail_page.dart';
import 'package:immobilier_app/presentation/pages/profile/profile_page.dart';
import 'package:immobilier_app/presentation/pages/profile/edit_profile_page.dart';
import 'package:immobilier_app/presentation/pages/profile/settings_page.dart';

class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: AppRoutes.login, // Route initiale
    routes: [
      // Authentication routes
      GoRoute(
        path: AppRoutes.login,
        name: 'login',
        pageBuilder: (context, state) => MaterialPage(
          key: state.pageKey,
          child: const LoginPage(),
        ),
      ),
      GoRoute(
        path: AppRoutes.verifyCode,
        name: 'verifyCode',
        pageBuilder: (context, state) => MaterialPage(
          key: state.pageKey,
          child: VerifyCodePage(
            arguments: state.extra as Map<String, dynamic>,
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.register,
        name: 'register',
        pageBuilder: (context, state) => MaterialPage(
          key: state.pageKey,
          child: const RegisterPage(),
        ),
      ),

      // Main dashboard route
      GoRoute(
        path: AppRoutes.main,
        name: 'main',
        pageBuilder: (context, state) => MaterialPage(
          key: state.pageKey,
          child: const MainScreen(),
        ),
      ),

      // Biens routes
      GoRoute(
        path: AppRoutes.biens,
        name: 'biens',
        pageBuilder: (context, state) => MaterialPage(
          key: state.pageKey,
          child: const BiensPage(),
        ),
      ),
      GoRoute(
        path: AppRoutes.bienDetail,
        name: 'bienDetail',
        pageBuilder: (context, state) => MaterialPage(
          key: state.pageKey,
          child: BienDetailPage(
            bienId: state.pathParameters['id']!,
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.addBien,
        name: 'addBien',
        pageBuilder: (context, state) => MaterialPage(
          key: state.pageKey,
          child: const AddBienPage(),
        ),
      ),
      GoRoute(
        path: AppRoutes.editBien,
        name: 'editBien',
        pageBuilder: (context, state) => MaterialPage(
          key: state.pageKey,
          child: EditBienPage(
            bienId: state.pathParameters['id']!,
          ),
        ),
      ),

      // Contrats routes
      GoRoute(
        path: AppRoutes.contrats,
        name: 'contrats',
        pageBuilder: (context, state) => MaterialPage(
          key: state.pageKey,
          child: const ContratsPage(),
        ),
      ),
      GoRoute(
        path: AppRoutes.contratDetail,
        name: 'contratDetail',
        pageBuilder: (context, state) => MaterialPage(
          key: state.pageKey,
          child: ContratDetailPage(
            contratId: state.pathParameters['id']!,
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.addContrat,
        name: 'addContrat',
        pageBuilder: (context, state) => MaterialPage(
          key: state.pageKey,
          child: const AddContratPage(),
        ),
      ),
      GoRoute(
        path: AppRoutes.renewContrat,
        name: 'renewContrat',
        pageBuilder: (context, state) => MaterialPage(
          key: state.pageKey,
          child: RenewContratPage(
            contratId: state.pathParameters['id']!,
          ),
        ),
      ),

      // Paiements routes
      GoRoute(
        path: AppRoutes.paiements,
        name: 'paiements',
        pageBuilder: (context, state) => MaterialPage(
          key: state.pageKey,
          child: const PaiementsPage(),
        ),
      ),
      GoRoute(
        path: AppRoutes.paiementDetail,
        name: 'paiementDetail',
        pageBuilder: (context, state) => MaterialPage(
          key: state.pageKey,
          child: PaiementDetailPage(
            paiementId: state.pathParameters['id']!,
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.addPaiement,
        name: 'addPaiement',
        pageBuilder: (context, state) => MaterialPage(
          key: state.pageKey,
          child: const AddPaiementPage(),
        ),
      ),
      GoRoute(
        path: AppRoutes.paymentMethod,
        name: 'paymentMethod',
        pageBuilder: (context, state) => MaterialPage(
          key: state.pageKey,
          child: const PaymentMethodPage(),
        ),
      ),

      // Documents routes
      GoRoute(
        path: AppRoutes.documents,
        name: 'documents',
        pageBuilder: (context, state) => MaterialPage(
          key: state.pageKey,
          child: const DocumentsPage(),
        ),
      ),
      GoRoute(
        path: AppRoutes.viewDocument,
        name: 'viewDocument',
        pageBuilder: (context, state) => MaterialPage(
          key: state.pageKey,
          child: ViewDocumentPage(
            documentId: state.pathParameters['id']!,
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.generateDocument,
        name: 'generateDocument',
        pageBuilder: (context, state) => MaterialPage(
          key: state.pageKey,
          child: const GenerateDocumentPage(),
        ),
      ),

      // Notifications routes
      GoRoute(
        path: AppRoutes.notifications,
        name: 'notifications',
        pageBuilder: (context, state) => MaterialPage(
          key: state.pageKey,
          child: const NotificationsPage(),
        ),
      ),
      GoRoute(
        path: AppRoutes.notificationDetail,
        name: 'notificationDetail',
        pageBuilder: (context, state) => MaterialPage(
          key: state.pageKey,
          child: NotificationDetailPage(
            notificationId: state.pathParameters['id']!,
          ),
        ),
      ),

      // Profile routes
      GoRoute(
        path: AppRoutes.profile,
        name: 'profile',
        pageBuilder: (context, state) => MaterialPage(
          key: state.pageKey,
          child: const ProfilePage(),
        ),
      ),
      GoRoute(
        path: AppRoutes.editProfile,
        name: 'editProfile',
        pageBuilder: (context, state) => MaterialPage(
          key: state.pageKey,
          child: const EditProfilePage(),
        ),
      ),
      GoRoute(
        path: AppRoutes.settings,
        name: 'settings',
        pageBuilder: (context, state) => MaterialPage(
          key: state.pageKey,
          child: const SettingsPage(),
        ),
      ),
    ],

    // Redirect logic
    redirect: (context, state) {
      // Add your authentication logic here
      // Example: Check if user is authenticated
      // final isAuthenticated = Provider.of<AuthProvider>(context, listen: false).isLoggedIn;

      // if (!isAuthenticated && state.location != AppRoutes.login) {
      //   return AppRoutes.login;
      // }

      // if (isAuthenticated && state.location == AppRoutes.login) {
      //   return AppRoutes.main;
      // }

      return null;
    },

    // Error page
    errorPageBuilder: (context, state) => MaterialPage(
      key: state.pageKey,
      child: Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.error_outline,
                size: 64,
                color: Colors.red,
              ),
              const SizedBox(height: 16),
              Text(
                'Page non trouvée',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(
                'La page que vous cherchez n\'existe pas',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => context.go(AppRoutes.main),
                child: const Text('Retour à l\'accueil'),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
