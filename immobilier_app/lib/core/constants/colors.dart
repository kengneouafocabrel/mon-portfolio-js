// lib/core/constants/colors.dart
import 'package:flutter/material.dart';

class AppColors {
  // Couleurs principales
  static const Color primary = Color(0xFF2E5BFF); // Bleu principal (alias)
  static const Color primaryColor = Color(0xFF2E5BFF); // Bleu principal
  static const Color secondaryColor = Color(0xFF00D4AA); // Vert
  static const Color accentColor = Color(0xFFFFB946); // Orange

  // Couleurs de texte
  static const Color textPrimary = Color(0xFF2E384D);
  static const Color textSecondary = Color(0xFF8798AD);
  static const Color textDisabled = Color(0xFFB0BAC9);

  // Couleurs de fond
  static const Color background = Color(0xFFF4F6FC);
  static const Color cardBackground = Color(0xFFFFFFFF);
  static const Color scaffoldBackground = Color(0xFFF8FAFC);

  // Couleurs d'état
  static const Color success = Color(0xFF2ECC71);
  static const Color warning = Color(0xFFFFB946);
  static const Color error = Color(0xFFE74C3C);
  static const Color info = Color(0xFF3498DB);

  // Couleurs neutres
  static const Color gray50 = Color(0xFFF8FAFC);
  static const Color gray100 = Color(0xFFF1F5F9);
  static const Color gray200 = Color(0xFFE2E8F0);
  static const Color gray300 = Color(0xFFCBD5E1);
  static const Color gray400 = Color(0xFF94A3B8);
  static const Color gray500 = Color(0xFF64748B);
  static const Color gray600 = Color(0xFF475569);
  static const Color gray700 = Color(0xFF334155);
  static const Color gray800 = Color(0xFF1E293B);
  static const Color gray900 = Color(0xFF0F172A);

  // Couleurs de statut des paiements
  static const Color paidColor = Color(0xFF2ECC71);
  static const Color pendingColor = Color(0xFFFFB946);
  static const Color overdueColor = Color(0xFFE74C3C);
  static const Color scheduledColor = Color(0xFF3498DB);
}
