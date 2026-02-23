// lib/presentation/pages/auth/login_page.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:immobilier_app/core/constants/colors.dart';
import 'package:immobilier_app/core/constants/routes.dart';
import 'package:immobilier_app/core/utils/validators.dart';
import 'package:immobilier_app/presentation/widgets/common/app_bar.dart';
import 'package:immobilier_app/presentation/widgets/custom/custom_button.dart';
import 'package:immobilier_app/presentation/widgets/custom/custom_textfield.dart';
import 'package:provider/provider.dart';
import 'package:immobilier_app/presentation/providers/auth_provider.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>(); // Clé pour le formulaire
  final _phoneController = TextEditingController(); // Contrôleur pour le numéro
  bool _isLoading = false; // État de chargement
  String? _otpId; // ID de l'OTP pour la vérification

  @override
  void dispose() {
    _phoneController.dispose(); // Nettoyage du contrôleur
    super.dispose();
  }

  // Méthode pour gérer la demande de code OTP
  Future<void> _requestOtp() async {
    // Validation du formulaire
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true; // Activation du chargement
    });

    try {
      final phoneNumber = _phoneController.text.trim();
      final authProvider = Provider.of<AuthProvider>(context, listen: false);

      // Appel au service d'authentification
      final result = await authProvider.requestOtp(phoneNumber);

      setState(() {
        _isLoading = false; // Désactivation du chargement
      });

      if (result['success'] == true) {
        // Sauvegarde de l'ID OTP et navigation vers la vérification
        _otpId = result['otpId'];
        context.go(
          AppRoutes.verifyCode,
          extra: {
            'phoneNumber': phoneNumber,
            'otpId': _otpId,
          },
        );
      } else {
        // Affichage d'un message d'erreur
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message']),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } catch (e) {
      setState(() {
        _isLoading = false; // Désactivation du chargement en cas d'erreur
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Une erreur est survenue'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background, // Fond de l'écran
      appBar: const CustomAppBar(
        title: 'Connexion',
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0), // Padding général
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // En-tête avec illustration et titre
              _buildHeader(),
              const SizedBox(height: 40), // Espacement

              // Formulaire de connexion
              _buildLoginForm(),
              const SizedBox(height: 32), // Espacement

              // Bouton de connexion
              _buildLoginButton(),
              const SizedBox(height: 24), // Espacement

              // Liens supplémentaires
              _buildAdditionalLinks(),
            ],
          ),
        ),
      ),
    );
  }

  // Widget pour l'en-tête
  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Illustration ou logo
        Container(
          height: 200, // Hauteur de l'illustration
          decoration: BoxDecoration(
            color: AppColors.primaryColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.home_work_outlined, // Icône immobilière
                  size: 80,
                  color: AppColors.primaryColor,
                ),
                const SizedBox(height: 16), // Espacement
                Text(
                  'Immobilier Pro', // Nom de l'application
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24), // Espacement
        Text(
          'Connectez-vous à votre compte', // Titre
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8), // Espacement
        Text(
          'Entrez votre numéro de téléphone pour recevoir un code de vérification', // Sous-titre
          style: TextStyle(
            fontSize: 16,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  // Widget pour le formulaire
  Widget _buildLoginForm() {
    return Form(
      key: _formKey, // Clé du formulaire
      child: Column(
        children: [
          CustomTextField(
            controller: _phoneController, // Contrôleur pour le numéro
            labelText: 'Numéro de téléphone', // Label du champ
            hintText: 'Ex: +33612345678', // Texte d'indication
            prefixIcon: const Icon(Icons.phone), // Icône du champ
            keyboardType: TextInputType.phone, // Type de clavier
            validator: Validators.validatePhone, // Validation du numéro
            onChanged: (value) {
              // Rafraîchissement de l'interface
              setState(() {});
            },
          ),
          const SizedBox(height: 16), // Espacement
          // Message d'information
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.info.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.info_outline,
                  color: AppColors.info,
                  size: 20,
                ),
                const SizedBox(width: 12), // Espacement
                Expanded(
                  child: Text(
                    'Un code de vérification sera envoyé par SMS',
                    style: TextStyle(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Widget pour le bouton de connexion
  Widget _buildLoginButton() {
    return CustomButton(
      text: 'Recevoir le code', // Texte du bouton
      isLoading: _isLoading, // État de chargement
      onPressed: _isLoading ? null : _requestOtp, // Action du bouton
      fullWidth: true, // Bouton pleine largeur
      icon: Icons.send, // Icône du bouton
    );
  }

  // Widget pour les liens supplémentaires
  Widget _buildAdditionalLinks() {
    return Column(
      children: [
        // Lien vers l'inscription
        TextButton(
          onPressed: () {
            context.go(AppRoutes.register);
          },
          child: Text(
            'Créer un nouveau compte', // Texte du lien
            style: TextStyle(
              color: AppColors.primaryColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(height: 16), // Espacement
        // Informations de contact
        Text(
          'Besoin d\'aide ? Contactez-nous au +237 681226933',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}
