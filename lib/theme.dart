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
  static const statusCreated = Color(0xFF1565C0);
  static const statusInProgress = Color(0xFFEF6C00);
  static const statusReady = Color(0xFF2E7D32);
  static const statusCompleted = Color(0xFF616161);
  static const statusCancelled = Color(0xFFC62828);
}

class AppSpacing {
  static const double xs = 4;
  static const double s = 8;
  static const double m = 12;
  static const double l = 16;
  static const double xl = 24;
}

class AppRadius {
  static const double plate = 24;
  static const double glass = 28;
  static const double sheet = 32;
  static const double field = 18;
  static const double bar = 40;
  static const double photo = 16;
}

const double glassOpacity = 0.55;
const double glassRimOpacity = 0.8;

class AppTextStyles {
  static const screenTitle = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w700,
  );
  static const sectionTitle = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
  );
  static const body = TextStyle(fontSize: 16);
  static const caption = TextStyle(fontSize: 13, color: AppColors.textMuted);
  static const price = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w700,
    color: AppColors.primary,
  );
}

ThemeData buildAppTheme() {
  const fieldCorners = BorderRadius.all(Radius.circular(AppRadius.field));
  final glass = AppColors.surface.withValues(alpha: glassOpacity);
  final rim = BorderSide(
    color: AppColors.surface.withValues(alpha: glassRimOpacity),
  );
  return ThemeData(
    colorScheme: const ColorScheme.light(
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
      outline: AppColors.outline,
      outlineVariant: AppColors.outline,
      error: AppColors.error,
      onErrorContainer: AppColors.error,
    ),
    textTheme: _buildTextTheme(),
    appBarTheme: const AppBarThemeData(
      backgroundColor: Colors.transparent,
      scrolledUnderElevation: 0,
      centerTitle: false,
    ),
    cardTheme: const CardThemeData(
      color: AppColors.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(AppRadius.plate)),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        shape: const StadiumBorder(),
        minimumSize: const Size.fromHeight(56),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        shape: const StadiumBorder(),
        minimumSize: const Size.fromHeight(56),
        backgroundColor: glass,
        foregroundColor: AppColors.text,
        side: rim,
      ),
    ),
    chipTheme: ChipThemeData(
      shape: const StadiumBorder(),
      side: rim,
      backgroundColor: glass,
      showCheckmark: false,
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        shape: const StadiumBorder(),
        side: rim,
        backgroundColor: glass,
        foregroundColor: AppColors.text,
        selectedBackgroundColor: AppColors.primary,
        selectedForegroundColor: AppColors.onPrimary,
      ),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: glass,
      border: const OutlineInputBorder(borderRadius: fieldCorners),
      enabledBorder: const OutlineInputBorder(
        borderRadius: fieldCorners,
        borderSide: BorderSide(color: AppColors.outline),
      ),
      floatingLabelBehavior: FloatingLabelBehavior.always,
      errorMaxLines: 2,
    ),
    snackBarTheme: const SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.surface,
      contentTextStyle: TextStyle(color: AppColors.text, fontSize: 16),
      shape: StadiumBorder(),
    ),
    dialogTheme: const DialogThemeData(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(AppRadius.sheet)),
      ),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.background,
      showDragHandle: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadius.sheet),
        ),
      ),
    ),
    navigationBarTheme: const NavigationBarThemeData(
      height: 68,
      backgroundColor: Colors.transparent,
      indicatorColor: AppColors.surface,
      iconTheme: WidgetStatePropertyAll(IconThemeData(color: AppColors.text)),
    ),
  );
}

TextTheme _buildTextTheme() {
  return TextTheme(
    displaySmall: _buildDisplayStyle(40),
    headlineMedium: _buildDisplayStyle(30),
    headlineSmall: _buildDisplayStyle(24),
    titleLarge: _buildDisplayStyle(20),
    titleSmall: _buildDisplayStyle(16),
    titleMedium: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
    bodyLarge: const TextStyle(fontSize: 16),
    bodyMedium: AppTextStyles.body,
    bodySmall: const TextStyle(fontSize: 13, color: AppColors.textMuted),
    labelLarge: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
  );
}

TextStyle _buildDisplayStyle(double fontSize) {
  return TextStyle(
    fontFamily: 'Unbounded',
    fontSize: fontSize,
    fontVariations: const [FontVariation('wght', 600)],
  );
}
