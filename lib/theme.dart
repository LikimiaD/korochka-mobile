import 'package:korochka/theme_colors.dart';
import 'package:material_ui/material_ui.dart';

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

ThemeData buildAppTheme({Brightness brightness = Brightness.light}) {
  const fieldCorners = BorderRadius.all(Radius.circular(AppRadius.field));
  final scheme = buildColorScheme(brightness);
  final plate = scheme.surfaceContainerLowest;
  final glass = plate.withValues(alpha: glassOpacity);
  final rim = BorderSide(color: plate.withValues(alpha: glassRimOpacity));
  return ThemeData(
    colorScheme: scheme,
    textTheme: _buildTextTheme(scheme),
    appBarTheme: const AppBarThemeData(
      backgroundColor: Colors.transparent,
      scrolledUnderElevation: 0,
      centerTitle: false,
    ),
    cardTheme: CardThemeData(
      color: plate,
      elevation: 0,
      shape: const RoundedRectangleBorder(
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
        foregroundColor: scheme.onSurface,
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
        foregroundColor: scheme.onSurface,
        selectedBackgroundColor: scheme.primary,
        selectedForegroundColor: scheme.onPrimary,
      ),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: glass,
      border: const OutlineInputBorder(borderRadius: fieldCorners),
      enabledBorder: OutlineInputBorder(
        borderRadius: fieldCorners,
        borderSide: BorderSide(color: scheme.outline),
      ),
      floatingLabelBehavior: FloatingLabelBehavior.always,
      errorMaxLines: 2,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: scheme.surfaceBright,
      contentTextStyle: const TextStyle(color: AppColors.text, fontSize: 16),
      shape: const StadiumBorder(),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: plate,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(AppRadius.sheet)),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: scheme.surface,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadius.sheet),
        ),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: 68,
      backgroundColor: Colors.transparent,
      indicatorColor: plate,
      iconTheme: WidgetStatePropertyAll(IconThemeData(color: scheme.onSurface)),
    ),
  );
}

TextTheme _buildTextTheme(ColorScheme scheme) {
  return TextTheme(
    displaySmall: _buildDisplayStyle(40),
    headlineMedium: _buildDisplayStyle(30),
    headlineSmall: _buildDisplayStyle(24),
    titleLarge: _buildDisplayStyle(20),
    titleSmall: _buildDisplayStyle(16),
    titleMedium: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
    bodyLarge: const TextStyle(fontSize: 16),
    bodyMedium: AppTextStyles.body,
    bodySmall: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant),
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
