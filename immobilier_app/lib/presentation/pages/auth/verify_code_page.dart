// lib/presentation/pages/auth/verify_code_page.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:immobilier_app/core/constants/colors.dart';
import 'package:immobilier_app/core/constants/routes.dart';
import 'package:immobilier_app/presentation/widgets/common/custom_appbar.dart';
import 'package:immobilier_app/presentation/providers/auth_provider.dart';
import 'package:immobilier_app/presentation/widgets/custom/custom_button.dart';
import 'package:provider/provider.dart';

class VerifyCodePage extends StatefulWidget {
  final Map<String, dynamic> arguments;

  const VerifyCodePage({super.key, required this.arguments});

  @override
  _VerifyCodePageState createState() => _VerifyCodePageState();
}

class _VerifyCodePageState extends State<VerifyCodePage> {
  final List<TextEditingController> _codeControllers =
      List.generate(6, (index) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(6, (index) => FocusNode());
  bool _isLoading = false;
  bool _isResending = false;
  int _resendTimer = 60;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startResendTimer();
    _setupFocusListeners();
  }

  @override
  void dispose() {
    for (var controller in _codeControllers) {
      controller.dispose();
    }
    for (var focusNode in _focusNodes) {
      focusNode.dispose();
    }
    _timer?.cancel();
    super.dispose();
  }

  void _startResendTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_resendTimer > 0) {
        setState(() {
          _resendTimer--;
        });
      } else {
        timer.cancel();
      }
    });
  }

  void _setupFocusListeners() {
    for (int i = 0; i < _focusNodes.length; i++) {
      _focusNodes[i].addListener(() {
        if (!_focusNodes[i].hasFocus && _codeControllers[i].text.isEmpty) {
          if (i > 0) {
            _focusNodes[i - 1].requestFocus();
          }
        }
      });
    }
  }

  void _onCodeChanged(int index, String value) {
    if (value.length == 1 && index < 5) {
      _focusNodes[index + 1].requestFocus();
    } else if (value.isEmpty && index > 0) {
      _focusNodes[index - 1].requestFocus();
    }

    // Vérifier si tous les champs sont remplis
    if (_isCodeComplete()) {
      _verifyCode();
    }
  }

  bool _isCodeComplete() {
    for (var controller in _codeControllers) {
      if (controller.text.isEmpty) return false;
    }
    return true;
  }

  String _getCompleteCode() {
    return _codeControllers.map((c) => c.text).join();
  }

  Future<void> _verifyCode() async {
    if (!_isCodeComplete()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final phoneNumber = widget.arguments['phoneNumber'];
      final otpId = widget.arguments['otpId'];
      final code = _getCompleteCode();

      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final result = await authProvider.verifyOtp(
        phoneNumber: phoneNumber,
        otp: code,
        otpId: otpId,
      );

      setState(() {
        _isLoading = false;
      });

      if (result['success'] == true) {
        // Connexion réussie, navigation vers le dashboard
        Navigator.pushNamedAndRemoveUntil(
          context,
          AppRoutes.main,
          (route) => false,
        );
      } else {
        // Affichage de l'erreur
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message']),
            backgroundColor: AppColors.error,
          ),
        );
        // Effacer les champs
        _clearCodeFields();
        _focusNodes[0].requestFocus();
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Erreur de vérification'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  void _clearCodeFields() {
    for (var controller in _codeControllers) {
      controller.clear();
    }
  }

  Future<void> _resendCode() async {
    if (_resendTimer > 0) return;

    setState(() {
      _isResending = true;
    });

    try {
      final phoneNumber = widget.arguments['phoneNumber'];
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final result = await authProvider.requestOtp(phoneNumber);

      if (result['success'] == true) {
        // Mise à jour de l'OTP ID
        widget.arguments['otpId'] = result['otpId'];

        // Réinitialisation du timer
        setState(() {
          _resendTimer = 60;
          _isResending = false;
        });
        _startResendTimer();

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Nouveau code envoyé'),
            backgroundColor: AppColors.success,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message']),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } catch (e) {
      setState(() {
        _isResending = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Erreur lors de l\'envoi du code'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const CustomAppBar(
        title: 'Vérification',
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // En-tête
              _buildHeader(),
              const SizedBox(height: 40),

              // Champs de code
              _buildCodeFields(),
              const SizedBox(height: 32),

              // Bouton de vérification
              _buildVerifyButton(),
              const SizedBox(height: 24),

              // Lien de renvoi
              _buildResendLink(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          Icons.verified_user_outlined,
          size: 80,
          color: AppColors.primaryColor,
        ),
        const SizedBox(height: 24),
        Text(
          'Vérification du code',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Entrez le code à 6 chiffres envoyé au ${widget.arguments['phoneNumber']}',
          style: TextStyle(
            fontSize: 16,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildCodeFields() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(6, (index) {
            return SizedBox(
              width: 50,
              child: TextField(
                controller: _codeControllers[index],
                focusNode: _focusNodes[index],
                textAlign: TextAlign.center,
                keyboardType: TextInputType.number,
                maxLength: 1,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
                decoration: InputDecoration(
                  counterText: '',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: AppColors.gray300),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: AppColors.primaryColor),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                ),
                onChanged: (value) => _onCodeChanged(index, value),
              ),
            );
          }),
        ),
        const SizedBox(height: 16),
        Text(
          'Le code expire dans 10 minutes',
          style: TextStyle(
            fontSize: 14,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildVerifyButton() {
    return CustomButton(
      text: 'Vérifier le code',
      isLoading: _isLoading,
      onPressed: _isLoading ? null : _verifyCode,
      fullWidth: true,
      icon: Icons.verified,
    );
  }

  Widget _buildResendLink() {
    return Center(
      child: Column(
        children: [
          TextButton(
            onPressed: _resendTimer > 0 || _isResending ? null : _resendCode,
            child: _isResending
                ? const CircularProgressIndicator()
                : Text(
                    _resendTimer > 0
                        ? 'Renvoyer le code ($_resendTimer s)'
                        : 'Renvoyer le code',
                    style: TextStyle(
                      color: _resendTimer > 0
                          ? AppColors.textDisabled
                          : AppColors.primaryColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
          ),
          const SizedBox(height: 16),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: Text(
              'Changer de numéro',
              style: TextStyle(
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
