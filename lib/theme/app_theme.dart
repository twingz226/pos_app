import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const bg = Color(0xFF070D1A);
  static const bgLight = Color(0xFF0F1826);
  static const surface = Color(0xFF131D2E);
  static const surfaceElevated = Color(0xFF1B2540);
  static const card = Color(0xFF162034);
  static const border = Color(0xFF1E2E45);
  static const borderLight = Color(0xFF2A3F60);
  static const accent = Color(0xFF00E5A0);
  static const accentDim = Color(0xFF00B87C);
  static const accentGlow = Color(0x2000E5A0);
  static const textPrimary = Color(0xFFEEF2FF);
  static const textSec = Color(0xFF7A90B0);
  static const textMuted = Color(0xFF3D4F68);
  static const success = Color(0xFF00E5A0);
  static const warning = Color(0xFFFFB800);
  static const danger = Color(0xFFFF4D6A);
  static const info = Color(0xFF4D9FFF);
  static const purple = Color(0xFFBF5AF2);
}

class AppTheme {
  // ─── Static color constants used by all screens ───────────────────────────
  static const Color bgDark = AppColors.bg;
  static const Color bgCard = AppColors.card;
  static const Color bgCardElevated = AppColors.surfaceElevated;
  static const Color bgSurface = AppColors.surface;
  static const Color borderColor = AppColors.border;
  static const Color borderLight = AppColors.borderLight;
  static const Color primary = AppColors.accent;
  static const Color secondary = AppColors.accentDim;
  static const Color accent = AppColors.purple;
  static const Color warning = AppColors.warning;
  static const Color danger = AppColors.danger;
  static const Color info = AppColors.info;
  static const Color success = AppColors.success;
  static const Color textPrimary = AppColors.textPrimary;
  static const Color textSecondary = AppColors.textSec;
  static const Color textMuted = AppColors.textMuted;

  // ─── Gradients ────────────────────────────────────────────────────────────
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [AppColors.accent, AppColors.accentDim],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static const LinearGradient successGradient = LinearGradient(
    colors: [Color(0xFF00E5A0), Color(0xFF00B87C)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static const LinearGradient warningGradient = LinearGradient(
    colors: [Color(0xFFFFB800), Color(0xFFE09800)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static const LinearGradient dangerGradient = LinearGradient(
    colors: [Color(0xFFFF4D6A), Color(0xFFD63050)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static const LinearGradient infoGradient = LinearGradient(
    colors: [Color(0xFF4D9FFF), Color(0xFF2680E0)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static const LinearGradient purpleGradient = LinearGradient(
    colors: [Color(0xFFBF5AF2), Color(0xFF9030C0)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static ThemeData get darkTheme => theme;
  static ThemeData get theme => ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppColors.bg,
        colorScheme: const ColorScheme.dark(
          primary: AppColors.accent,
          secondary: AppColors.accentDim,
          surface: AppColors.surface,
          error: AppColors.danger,
          onPrimary: AppColors.bg,
          onSurface: AppColors.textPrimary,
        ),
        textTheme: GoogleFonts.spaceGroteskTextTheme(ThemeData.dark().textTheme)
            .copyWith(
          displayLarge: GoogleFonts.dmSans(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w800,
              fontSize: 32,
              letterSpacing: -1.0),
          displayMedium: GoogleFonts.dmSans(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w700,
              fontSize: 26),
          titleLarge: GoogleFonts.dmSans(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w700,
              fontSize: 20),
          titleMedium: GoogleFonts.dmSans(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
              fontSize: 16),
          bodyLarge: GoogleFonts.spaceGrotesk(
              color: AppColors.textPrimary, fontSize: 15),
          bodyMedium:
              GoogleFonts.spaceGrotesk(color: AppColors.textSec, fontSize: 14),
          labelLarge: GoogleFonts.spaceGrotesk(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
              fontSize: 14),
          labelSmall: GoogleFonts.spaceGrotesk(
              color: AppColors.textSec, fontSize: 11, letterSpacing: 0.8),
        ),
        cardTheme: CardThemeData(
          color: AppColors.card,
          elevation: 0,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: const BorderSide(color: AppColors.border)),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: AppColors.surfaceElevated,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.border)),
          enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.border)),
          focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide:
                  const BorderSide(color: AppColors.accent, width: 1.5)),
          errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.danger)),
          hintStyle: GoogleFonts.spaceGrotesk(
              color: AppColors.textMuted, fontSize: 14),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.accent,
          foregroundColor: AppColors.bg,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle:
              GoogleFonts.dmSans(fontWeight: FontWeight.w700, fontSize: 15),
          elevation: 0,
        )),
        dividerTheme:
            const DividerThemeData(color: AppColors.border, thickness: 1),
        snackBarTheme: SnackBarThemeData(
          backgroundColor: AppColors.surfaceElevated,
          contentTextStyle:
              GoogleFonts.spaceGrotesk(color: AppColors.textPrimary),
        ),
      );
}

// ─── Helper functions used by screens ────────────────────────────────────────
BoxDecoration glassCard({Color? borderColor}) => BoxDecoration(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: borderColor ?? AppColors.border),
      boxShadow: [
        BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 12,
            offset: const Offset(0, 4))
      ],
    );

BoxDecoration glowDecoration(Color color) => BoxDecoration(
      color: color.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: color.withValues(alpha: 0.3)),
      boxShadow: [
        BoxShadow(color: color.withValues(alpha: 0.1), blurRadius: 8)
      ],
    );

BoxDecoration gradientCard(LinearGradient gradient) => BoxDecoration(
      gradient: gradient,
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(
            color: gradient.colors.first.withValues(alpha: 0.25),
            blurRadius: 12,
            offset: const Offset(0, 4))
      ],
    );
