// lib/presentation/widgets/custom/custom_textfield.dart
import 'package:flutter/material.dart';
import 'package:immobilier_app/core/constants/colors.dart';

class CustomTextField extends StatefulWidget {
  final TextEditingController controller; // Contrôleur du champ
  final String? labelText; // Texte du label
  final String? hintText; // Texte d'indication
  final TextInputType keyboardType; // Type de clavier
  final bool obscureText; // Texte masqué (pour les mots de passe)
  final bool enabled; // Champ activé/désactivé
  final int? maxLines; // Nombre maximum de lignes
  final int? maxLength; // Longueur maximale
  final dynamic prefixIcon; // Icône de préfixe (IconData ou Widget)
  final Widget? suffixIcon; // Icône de suffixe
  final String? Function(String?)? validator; // Fonction de validation
  final void Function(String)? onChanged; // Callback lors du changement
  final void Function(String)? onSubmitted; // Callback lors de la soumission
  final FocusNode? focusNode; // Nœud de focus
  final TextInputAction? textInputAction; // Action du clavier
  final bool autocorrect; // Correction automatique
  final bool enableSuggestions; // Suggestions
  final TextCapitalization textCapitalization; // Capitalisation
  final EdgeInsetsGeometry? contentPadding; // Padding interne
  final double borderRadius; // Rayon des coins
  final Color? borderColor; // Couleur de la bordure
  final Color? focusedBorderColor; // Couleur de la bordure focus
  final Color? errorBorderColor; // Couleur de la bordure d'erreur
  final Color? fillColor; // Couleur de remplissage
  final TextStyle? labelStyle; // Style du label
  final TextStyle? hintStyle; // Style de l'indication
  final TextStyle? textStyle; // Style du texte
  final TextStyle? errorStyle; // Style de l'erreur
  final String? errorText; // Texte d'erreur personnalisé
  final bool isRequired; // Champ obligatoire

  const CustomTextField({
    super.key,
    required this.controller,
    this.labelText,
    this.hintText,
    this.keyboardType = TextInputType.text,
    this.obscureText = false,
    this.enabled = true,
    this.maxLines = 1,
    this.maxLength,
    this.prefixIcon,
    this.suffixIcon,
    this.validator,
    this.onChanged,
    this.onSubmitted,
    this.focusNode,
    this.textInputAction,
    this.autocorrect = true,
    this.enableSuggestions = true,
    this.textCapitalization = TextCapitalization.none,
    this.contentPadding,
    this.borderRadius = 8.0,
    this.borderColor,
    this.focusedBorderColor,
    this.errorBorderColor,
    this.fillColor,
    this.labelStyle,
    this.hintStyle,
    this.textStyle,
    this.errorStyle,
    this.errorText,
    this.isRequired = false,
  });

  @override
  _CustomTextFieldState createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  bool _isFocused = false; // État du focus
  bool _showError = false; // Affichage de l'erreur
  String? _errorMessage; // Message d'erreur

  @override
  void initState() {
    super.initState();
    // Initialisation du focus node si non fourni
    widget.focusNode?.addListener(_onFocusChange);
  }

  @override
  void dispose() {
    widget.focusNode?.removeListener(_onFocusChange);
    super.dispose();
  }

  void _onFocusChange() {
    setState(() {
      _isFocused = widget.focusNode?.hasFocus ?? false;
    });
  }

  void _validateField(String value) {
    if (widget.validator != null) {
      final error = widget.validator!(value);
      setState(() {
        _errorMessage = error;
        _showError = error != null;
      });
    }
  }

  Widget? _buildPrefixIcon() {
    if (widget.prefixIcon != null) {
      return Padding(
        padding: const EdgeInsets.only(left: 12, right: 8),
        child: widget.prefixIcon is IconData
            ? Icon(widget.prefixIcon as IconData)
            : widget.prefixIcon as Widget,
      );
    }
    return null;
  }

  Widget? _buildSuffixIcon() {
    if (widget.suffixIcon != null) {
      return Padding(
        padding: const EdgeInsets.only(left: 8, right: 12),
        child: widget.suffixIcon,
      );
    }
    return null;
  }

  InputDecoration _buildDecoration(BuildContext context) {
    final borderColor = _showError
        ? widget.errorBorderColor ?? AppColors.error
        : _isFocused
            ? widget.focusedBorderColor ?? AppColors.primaryColor
            : widget.borderColor ?? AppColors.gray300;

    return InputDecoration(
      labelText: widget.isRequired
          ? '${widget.labelText} *' // Ajout de l'astérisque pour les champs obligatoires
          : widget.labelText,
      hintText: widget.hintText,
      prefixIcon: _buildPrefixIcon(),
      suffixIcon: _buildSuffixIcon(),
      contentPadding: widget.contentPadding ??
          const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(widget.borderRadius),
        borderSide: BorderSide(color: borderColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(widget.borderRadius),
        borderSide: BorderSide(color: borderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(widget.borderRadius),
        borderSide: BorderSide(
          color: widget.focusedBorderColor ?? AppColors.primaryColor,
          width: 2,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(widget.borderRadius),
        borderSide: BorderSide(
          color: widget.errorBorderColor ?? AppColors.error,
          width: 2,
        ),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(widget.borderRadius),
        borderSide: BorderSide(
          color: widget.errorBorderColor ?? AppColors.error,
          width: 2,
        ),
      ),
      filled: true,
      fillColor: widget.fillColor ??
          (widget.enabled ? Colors.white : AppColors.gray100),
      labelStyle: widget.labelStyle ??
          TextStyle(
            color: _showError
                ? AppColors.error
                : _isFocused
                    ? AppColors.primaryColor
                    : AppColors.textSecondary,
            fontSize: 14,
            fontWeight: FontWeight.w400,
          ),
      hintStyle: widget.hintStyle ??
          TextStyle(
            color: AppColors.textDisabled,
            fontSize: 14,
            fontWeight: FontWeight.w400,
          ),
      errorText: _errorMessage ?? widget.errorText,
      errorStyle: widget.errorStyle ??
          TextStyle(
            color: AppColors.error,
            fontSize: 12,
            fontWeight: FontWeight.w400,
          ),
      errorMaxLines: 2,
      counterStyle: TextStyle(
        color: AppColors.textDisabled,
        fontSize: 12,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: widget.controller,
          focusNode: widget.focusNode,
          keyboardType: widget.keyboardType,
          obscureText: widget.obscureText,
          enabled: widget.enabled,
          maxLines: widget.maxLines,
          maxLength: widget.maxLength,
          textInputAction: widget.textInputAction,
          autocorrect: widget.autocorrect,
          enableSuggestions: widget.enableSuggestions,
          textCapitalization: widget.textCapitalization,
          style: widget.textStyle ??
              TextStyle(
                color: widget.enabled
                    ? AppColors.textPrimary
                    : AppColors.textDisabled,
                fontSize: 16,
                fontWeight: FontWeight.w400,
              ),
          decoration: _buildDecoration(context),
          onChanged: (value) {
            _validateField(value);
            widget.onChanged?.call(value);
          },
          onSubmitted: (value) {
            widget.onSubmitted?.call(value);
          },
          onTapOutside: (_) {
            // Valider lorsque l'utilisateur tape en dehors
            if (widget.controller.text.isNotEmpty) {
              _validateField(widget.controller.text);
            }
          },
        ),
        if (widget.maxLength != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Align(
              alignment: Alignment.centerRight,
              child: Text(
                '${widget.controller.text.length}/${widget.maxLength}',
                style: TextStyle(
                  color: AppColors.textDisabled,
                  fontSize: 12,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
