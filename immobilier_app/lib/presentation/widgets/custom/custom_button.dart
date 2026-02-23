// lib/presentation/widgets/custom/custom_button.dart
import 'package:flutter/material.dart';
import 'package:immobilier_app/core/constants/colors.dart';

class CustomButton extends StatelessWidget {
  final String text; // Texte du bouton
  final VoidCallback? onPressed; // Fonction de callback
  final bool isLoading; // État de chargement
  final Color? backgroundColor; // Couleur de fond
  final Color? textColor; // Couleur du texte
  final Color? borderColor; // Couleur de la bordure
  final double? width; // Largeur personnalisée
  final double? height; // Hauteur personnalisée
  final bool fullWidth; // Pleine largeur
  final IconData? icon; // Icône optionnelle
  final double borderRadius; // Rayon des coins
  final EdgeInsetsGeometry padding; // Padding interne
  final TextStyle? textStyle; // Style du texte personnalisé
  final bool disabled; // État désactivé

  const CustomButton({
    super.key,
    required this.text,
    this.onPressed,
    this.isLoading = false,
    this.backgroundColor,
    this.textColor,
    this.borderColor,
    this.width,
    this.height,
    this.fullWidth = false,
    this.icon,
    this.borderRadius = 8.0,
    this.padding = const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
    this.textStyle,
    this.disabled = false,
  });

  @override
  Widget build(BuildContext context) {
    // Détermination de la largeur finale
    final finalWidth =
        fullWidth ? double.infinity : width ?? (icon != null ? null : 200);

    // Détermination de la couleur de fond
    final finalBackgroundColor = disabled
        ? AppColors.gray300
        : backgroundColor ?? AppColors.primaryColor;

    // Détermination de la couleur du texte
    final finalTextColor = textColor ?? Colors.white;

    // Détermination de la couleur de la bordure
    final finalBorderColor = borderColor ?? Colors.transparent;

    return Container(
      width: finalWidth,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: finalBorderColor,
          width: 1.5,
        ),
      ),
      child: ElevatedButton(
        onPressed: disabled || isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: finalBackgroundColor,
          disabledBackgroundColor: AppColors.gray300,
          foregroundColor: finalTextColor,
          padding: padding,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius),
          ),
          elevation: 0,
          shadowColor: Colors.transparent,
        ),
        child: isLoading
            ? _buildLoadingIndicator(finalTextColor)
            : _buildButtonContent(finalTextColor),
      ),
    );
  }

  // Widget pour l'indicateur de chargement
  Widget _buildLoadingIndicator(Color textColor) {
    return SizedBox(
      width: 20,
      height: 20,
      child: CircularProgressIndicator(
        strokeWidth: 2,
        valueColor: AlwaysStoppedAnimation<Color>(textColor),
      ),
    );
  }

  // Widget pour le contenu du bouton
  Widget _buildButtonContent(Color textColor) {
    final content = Text(
      text,
      style: textStyle ??
          TextStyle(
            color: textColor,
            fontSize: 16,
            fontWeight: FontWeight.w600,
            fontFamily: 'Poppins',
          ),
    );

    if (icon != null) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 20, color: textColor),
          const SizedBox(width: 8),
          content,
        ],
      );
    }

    return content;
  }
}
