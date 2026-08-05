import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const Color surface = Color(0xFFFBF9F5);
  static const Color surfaceDim = Color(0xFFDBDAD6);
  static const Color surfaceContainerLowest = Color(0xFFFFFFFF);
  static const Color surfaceContainerLow = Color(0xFFF5F3EF);
  static const Color surfaceContainer = Color(0xFFEFEEEA);
  static const Color surfaceContainerHigh = Color(0xFFEAE8E4);
  static const Color surfaceContainerHighest = Color(0xFFE4E2DE);
  static const Color onSurface = Color(0xFF1B1C1A);
  static const Color onSurfaceVariant = Color(0xFF404944);
  static const Color inverseSurface = Color(0xFF30312E);
  static const Color inverseOnSurface = Color(0xFFF2F0ED);
  static const Color outline = Color(0xFF717974);
  static const Color outlineVariant = Color(0xFFC0C8C3);
  static const Color primary = Color(0xFF001E15);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color primaryContainer = Color(0xFF003527);
  static const Color onPrimaryContainer = Color(0xFF709F8C);
  static const Color inversePrimary = Color(0xFFA0D1BC);
  static const Color secondary = Color(0xFF735C00);
  static const Color onSecondary = Color(0xFFFFFFFF);
  static const Color secondaryContainer = Color(0xFFFDDD7C);
  static const Color onSecondaryContainer = Color(0xFF776005);
  static const Color tertiary = Color(0xFF001E14);
  static const Color onTertiary = Color(0xFFFFFFFF);
  static const Color tertiaryContainer = Color(0xFF0E3427);
  static const Color onTertiaryContainer = Color(0xFF779D8C);
  static const Color error = Color(0xFFBA1A1A);
  static const Color onError = Color(0xFFFFFFFF);
  static const Color errorContainer = Color(0xFFFFDAD6);
  static const Color onErrorContainer = Color(0xFF93000A);
  static const Color primaryFixed = Color(0xFFBCEDD8);
  static const Color primaryFixedDim = Color(0xFFA0D1BC);
  static const Color secondaryFixed = Color(0xFFFFE085);
  static const Color secondaryFixedDim = Color(0xFFE3C466);
  static const Color background = Color(0xFFFBF9F5);

  // Glass card: white at 80% opacity
  static Color glassWhite = Colors.white.withValues(alpha: 0.8);
  static Color glassStroke = Colors.white.withValues(alpha: 0.4);
}

class AppDarkColors {
  static const Color surface = Color(0xFF1B1C1A);
  static const Color background = Color(0xFF1B1C1A);
  static const Color onSurface = Color(0xFFE4E2DE);
  static const Color primary = Color(0xFFA0D1BC);
  static const Color onPrimary = Color(0xFF003829);
  static const Color primaryContainer = Color(0xFF00513E);
  static const Color onPrimaryContainer = Color(0xFFBCEDD8);
  static const Color secondary = Color(0xFFE3C466);
  static const Color onSecondary = Color(0xFF3C2F00);
  static const Color secondaryContainer = Color(0xFF574500);
  static const Color onSecondaryContainer = Color(0xFFFFE085);
  static const Color error = Color(0xFFFFB4AB);
  static const Color onError = Color(0xFF690005);
  static const Color errorContainer = Color(0xFF93000A);
  static const Color onErrorContainer = Color(0xFFFFDAD6);
  static const Color surfaceContainerHighest = Color(0xFF353634);
  static const Color surfaceContainerHigh = Color(0xFF2F312F);
  static const Color surfaceContainer = Color(0xFF292A28);
  static const Color surfaceContainerLow = Color(0xFF242523);
  static const Color surfaceContainerLowest = Color(0xFF131312);
  static const Color onSurfaceVariant = Color(0xFFC0C8C3);
  static const Color outline = Color(0xFF8B938D);
  static const Color outlineVariant = Color(0xFF404944);
  static const Color inverseSurface = Color(0xFFE4E2DE);
  static const Color inverseOnSurface = Color(0xFF30312E);
  static const Color inversePrimary = Color(0xFF006B52);
  static const Color tertiary = Color(0xFFA0D1BC);
  static const Color onTertiary = Color(0xFF003829);
  static const Color tertiaryContainer = Color(0xFF00513E);
  static const Color onTertiaryContainer = Color(0xFFBCEDD8);
}

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: const ColorScheme.light(
        surface: AppColors.surface,
        primary: AppColors.primary,
        onPrimary: AppColors.onPrimary,
        primaryContainer: AppColors.primaryContainer,
        onPrimaryContainer: AppColors.onPrimaryContainer,
        secondary: AppColors.secondary,
        onSecondary: AppColors.onSecondary,
        secondaryContainer: AppColors.secondaryContainer,
        onSecondaryContainer: AppColors.onSecondaryContainer,
        tertiary: AppColors.tertiary,
        onTertiary: AppColors.onTertiary,
        tertiaryContainer: AppColors.tertiaryContainer,
        onTertiaryContainer: AppColors.onTertiaryContainer,
        error: AppColors.error,
        onError: AppColors.onError,
        errorContainer: AppColors.errorContainer,
        onErrorContainer: AppColors.onErrorContainer,
        outline: AppColors.outline,
        outlineVariant: AppColors.outlineVariant,
        inverseSurface: AppColors.inverseSurface,
        onInverseSurface: AppColors.inverseOnSurface,
        inversePrimary: AppColors.inversePrimary,
        surfaceContainerLowest: AppColors.surfaceContainerLowest,
        surfaceContainerLow: AppColors.surfaceContainerLow,
        surfaceContainer: AppColors.surfaceContainer,
        surfaceContainerHigh: AppColors.surfaceContainerHigh,
        surfaceContainerHighest: AppColors.surfaceContainerHighest,
        onSurface: AppColors.onSurface,
        onSurfaceVariant: AppColors.onSurfaceVariant,
      ),
      textTheme: TextTheme(
        displayLarge: GoogleFonts.ibmPlexSansArabic(
          fontSize: 40,
          fontWeight: FontWeight.w600,
          height: 48 / 40,
          color: AppColors.onSurface,
            letterSpacing: -0.50
        ),
        headlineLarge: GoogleFonts.ibmPlexSansArabic(
          fontSize: 28,
          fontWeight: FontWeight.w600,
          height: 36 / 28,
          color: AppColors.onSurface,
            letterSpacing: -0.50
        ),
        headlineMedium: GoogleFonts.ibmPlexSansArabic(
          fontSize: 22,
          fontWeight: FontWeight.w500,
          height: 28 / 22,
          color: AppColors.onSurface,
            letterSpacing: -0.50
        ),
        bodyLarge: GoogleFonts.ibmPlexSansArabic(
          fontSize: 18,
          fontWeight: FontWeight.w400,
          height: 28 / 18,
          color: AppColors.onSurface,
          letterSpacing: -0.50
        ),
        bodyMedium: GoogleFonts.ibmPlexSansArabic(
          fontSize: 16,
          fontWeight: FontWeight.w400,
          height: 24 / 16,
          color: AppColors.onSurface,
            letterSpacing: -0.50
        ),
        labelLarge: GoogleFonts.ibmPlexSansArabic(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          height: 20 / 14,
          color: AppColors.onSurface,
            letterSpacing: -0.50
        ),
        labelSmall: GoogleFonts.ibmPlexSansArabic(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          height: 16 / 12,
          color: AppColors.onSurface,
            letterSpacing: -0.50
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.surface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: GoogleFonts.ibmPlexSansArabic(
          fontSize: 22,
          fontWeight: FontWeight.w600,
          color: AppColors.onSurface,
        ),
        iconTheme: const IconThemeData(color: AppColors.onSurface),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.outlineVariant,
        thickness: 1,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.onPrimary;
          }
          return AppColors.outline;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.primaryContainer;
          }
          return AppColors.surfaceContainerHighest;
        }),
      ),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppDarkColors.background,
      colorScheme: const ColorScheme.dark(
        surface: AppDarkColors.surface,
        primary: AppDarkColors.primary,
        onPrimary: AppDarkColors.onPrimary,
        primaryContainer: AppDarkColors.primaryContainer,
        onPrimaryContainer: AppDarkColors.onPrimaryContainer,
        secondary: AppDarkColors.secondary,
        onSecondary: AppDarkColors.onSecondary,
        secondaryContainer: AppDarkColors.secondaryContainer,
        onSecondaryContainer: AppDarkColors.onSecondaryContainer,
        tertiary: AppDarkColors.tertiary,
        onTertiary: AppDarkColors.onTertiary,
        tertiaryContainer: AppDarkColors.tertiaryContainer,
        onTertiaryContainer: AppDarkColors.onTertiaryContainer,
        error: AppDarkColors.error,
        onError: AppDarkColors.onError,
        errorContainer: AppDarkColors.errorContainer,
        onErrorContainer: AppDarkColors.onErrorContainer,
        outline: AppDarkColors.outline,
        outlineVariant: AppDarkColors.outlineVariant,
        inverseSurface: AppDarkColors.inverseSurface,
        onInverseSurface: AppDarkColors.inverseOnSurface,
        inversePrimary: AppDarkColors.inversePrimary,
        surfaceContainerLowest: AppDarkColors.surfaceContainerLowest,
        surfaceContainerLow: AppDarkColors.surfaceContainerLow,
        surfaceContainer: AppDarkColors.surfaceContainer,
        surfaceContainerHigh: AppDarkColors.surfaceContainerHigh,
        surfaceContainerHighest: AppDarkColors.surfaceContainerHighest,
        onSurface: AppDarkColors.onSurface,
        onSurfaceVariant: AppDarkColors.onSurfaceVariant,
      ),
      textTheme: TextTheme(

        displayLarge: GoogleFonts.ibmPlexSansArabic(
          fontSize: 40,
          fontWeight: FontWeight.w600,
          height: 48 / 40,
          color: AppDarkColors.onSurface,
            letterSpacing: -0.50
        ),
        headlineLarge: GoogleFonts.ibmPlexSansArabic(
          fontSize: 28,
          fontWeight: FontWeight.w600,
          height: 36 / 28,
          color: AppDarkColors.onSurface,
            letterSpacing: -0.50
        ),
        headlineMedium: GoogleFonts.ibmPlexSansArabic(
          fontSize: 22,
          fontWeight: FontWeight.w500,
          height: 28 / 22,
          color: AppDarkColors.onSurface,
            letterSpacing: -0.50
        ),
        bodyLarge: GoogleFonts.ibmPlexSansArabic(
          fontSize: 18,
          fontWeight: FontWeight.w400,
          height: 28 / 18,
          color: AppDarkColors.onSurface,
          letterSpacing: -0.50
        ),
        bodyMedium: GoogleFonts.ibmPlexSansArabic(
          fontSize: 16,
          fontWeight: FontWeight.w400,
          height: 24 / 16,
          color: AppDarkColors.onSurface,
            letterSpacing: -0.50
        ),
        labelLarge: GoogleFonts.ibmPlexSansArabic(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          height: 20 / 14,
          color: AppDarkColors.onSurface,
          letterSpacing: -0.50
        ),
        labelSmall: GoogleFonts.ibmPlexSansArabic(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          height: 16 / 12,
          color: AppDarkColors.onSurface,
          letterSpacing: -0.50
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppDarkColors.surface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: GoogleFonts.ibmPlexSansArabic(
          fontSize: 22,
          fontWeight: FontWeight.w600,
          color: AppDarkColors.onSurface,
        ),
        iconTheme: const IconThemeData(color: AppDarkColors.onSurface),
      ),
      dividerTheme: const DividerThemeData(
        color: AppDarkColors.outlineVariant,
        thickness: 1,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppDarkColors.onPrimary;
          }
          return AppDarkColors.outline;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppDarkColors.primaryContainer;
          }
          return AppDarkColors.surfaceContainerHighest;
        }),
      ),
    );
  }
}
