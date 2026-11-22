import 'package:material_ui/material_ui.dart';

class AppColors {
  static const primary = Color(0xFF2B2A27);
  static const onPrimary = Color(0xFFFFFFFF);
  static const accent = Color(0xFFFF5A1F);
  static const background = Color(0xFFEEF1F6);
  static const surface = Color(0xFFFFFFFF);
  static const text = Color(0xFF2B2A27);
  static const textMuted = Color(0xFF7A776F);
  static const outline = Color(0xFFE3E6EC);
  static const error = Color(0xFFC62828);
  static const glowHot = Color(0xFFFF8A3D);
  static const glowSoft = Color(0xFFFFD9B0);
  static const darkBackground = Color(0xFF14100D);
  static const darkSurface = Color(0xFF2A211B);
  static const darkPhotoPlate = Color(0xFFF6EFE6);
  static const darkText = Color(0xFFF6EFE6);
  static const darkTextMuted = Color(0xFFA39C94);
  static const darkOutline = Color(0xFF3D322B);
  static const darkError = Color(0xFFEF5350);
  static const darkGlowHot = Color(0xFF8A3A12);
  static const darkGlowSoft = Color(0xFF3D1E0E);
  static const statusCreated = Color(0xFF1565C0);
  static const statusInProgress = Color(0xFFEF6C00);
  static const statusReady = Color(0xFF2E7D32);
  static const statusCompleted = Color(0xFF616161);
  static const statusCancelled = Color(0xFFC62828);
}

ColorScheme buildColorScheme(Brightness brightness) {
  if (brightness == Brightness.dark) {
    return const ColorScheme.dark(
      primary: AppColors.accent,
      onPrimary: AppColors.text,
      secondary: AppColors.darkText,
      onSecondary: AppColors.text,
      tertiary: AppColors.accent,
      onTertiary: AppColors.text,
      surface: AppColors.darkBackground,
      onSurface: AppColors.darkText,
      onSurfaceVariant: AppColors.darkTextMuted,
      surfaceContainerLowest: AppColors.darkSurface,
      surfaceBright: AppColors.darkPhotoPlate,
      outline: AppColors.darkOutline,
      outlineVariant: AppColors.darkOutline,
      error: AppColors.darkError,
      onErrorContainer: AppColors.darkError,
    );
  }
  return const ColorScheme.light(
    primary: AppColors.primary,
    onPrimary: AppColors.onPrimary,
    secondary: AppColors.primary,
    onSecondary: AppColors.onPrimary,
    tertiary: AppColors.accent,
    onTertiary: AppColors.onPrimary,
    surface: AppColors.background,
    onSurface: AppColors.text,
    onSurfaceVariant: AppColors.textMuted,
    surfaceContainerLowest: AppColors.surface,
    surfaceBright: AppColors.surface,
    outline: AppColors.outline,
    outlineVariant: AppColors.outline,
    error: AppColors.error,
    onErrorContainer: AppColors.error,
  );
}
