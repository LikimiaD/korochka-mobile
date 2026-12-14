import 'package:flutter_test/flutter_test.dart';
import 'package:korochka/theme.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('buildAppTheme: colors', () {
    final scheme = buildAppTheme().colorScheme;
    expect(scheme.surface, const Color(0xFFEEF1F6));
    expect(scheme.primary, const Color(0xFF2B2A27));
    expect(scheme.tertiary, const Color(0xFFFF5A1F));
    expect(scheme.error, const Color(0xFFC62828));
    expect(scheme.onSurfaceVariant, const Color(0xFF7A776F));
  });

  test('buildAppTheme: light colors', () {
    final theme = buildAppTheme(brightness: Brightness.light);
    final scheme = theme.colorScheme;
    expect(theme.brightness, Brightness.light);
    expect(scheme, buildAppTheme().colorScheme);
    expect(scheme.surface, const Color(0xFFEEF1F6));
    expect(scheme.onSurface, const Color(0xFF2B2A27));
    expect(scheme.onSurfaceVariant, const Color(0xFF7A776F));
    expect(scheme.primary, const Color(0xFF2B2A27));
    expect(scheme.onPrimary, const Color(0xFFFFFFFF));
    expect(scheme.surfaceContainerLowest, const Color(0xFFFFFFFF));
    expect(scheme.surfaceBright, const Color(0xFFFFFFFF));
  });

  test('buildAppTheme: dark colors', () {
    final theme = buildAppTheme(brightness: Brightness.dark);
    final scheme = theme.colorScheme;
    expect(theme.brightness, Brightness.dark);
    expect(scheme.surface, const Color(0xFF14100D));
    expect(scheme.onSurface, const Color(0xFFF6EFE6));
    expect(scheme.onSurfaceVariant, const Color(0xFFA39C94));
    expect(scheme.primary, const Color(0xFFFF5A1F));
    expect(scheme.onPrimary, const Color(0xFF2B2A27));
    expect(scheme.tertiary, const Color(0xFFFF5A1F));
    expect(scheme.secondary, const Color(0xFFF6EFE6));
    expect(scheme.onSecondary, const Color(0xFF2B2A27));
    expect(scheme.surfaceBright, const Color(0xFFF6EFE6));
    expect(scheme.surfaceContainerLowest.computeLuminance(), lessThan(0.1));
  });

  test('buildAppTheme: dark parts follow the dark colors', () {
    final theme = buildAppTheme(brightness: Brightness.dark);
    final scheme = theme.colorScheme;
    final segment = theme.segmentedButtonTheme.style!;
    final selected = {WidgetState.selected};
    expect(segment.backgroundColor!.resolve(selected), scheme.primary);
    expect(segment.foregroundColor!.resolve(selected), scheme.onPrimary);
    expect(segment.foregroundColor!.resolve({}), scheme.onSurface);
    expect(theme.cardTheme.color, scheme.surfaceContainerLowest);
    expect(theme.dialogTheme.backgroundColor, scheme.surfaceContainerLowest);
    expect(theme.bottomSheetTheme.backgroundColor, scheme.surface);
    expect(theme.textTheme.bodySmall!.color, scheme.onSurfaceVariant);
    expect(theme.textTheme.titleLarge!.color, scheme.onSurface);
    expect(
      theme.inputDecorationTheme.enabledBorder!.borderSide.color,
      scheme.outline,
    );
  });

  test('buildAppTheme: bottom sheet has the background color', () {
    final theme = buildAppTheme();
    expect(theme.bottomSheetTheme.backgroundColor, theme.colorScheme.surface);
    expect(
      theme.bottomSheetTheme.backgroundColor,
      isNot(theme.colorScheme.surfaceContainerLowest),
    );
  });

  test('buildAppTheme: text styles', () {
    final text = buildAppTheme().textTheme;
    expect(text.headlineMedium!.fontFamily, 'Unbounded');
    expect(text.headlineMedium!.fontSize, 30);
    expect(text.displaySmall!.fontSize, 40);
    expect(text.headlineSmall!.fontSize, 24);
    expect(text.titleLarge!.fontSize, 20);
    expect(text.titleSmall!.fontFamily, 'Unbounded');
    expect(text.titleSmall!.fontSize, 16);
    expect(text.bodySmall!.fontSize, 13);
  });

  test('buildAppTheme: selected segment is dark with white text', () {
    final style = buildAppTheme().segmentedButtonTheme.style!;
    final selected = {WidgetState.selected};
    expect(style.backgroundColor!.resolve(selected), const Color(0xFF2B2A27));
    expect(style.foregroundColor!.resolve(selected), const Color(0xFFFFFFFF));
    expect(style.foregroundColor!.resolve({}), const Color(0xFF2B2A27));
  });

  test('buildAppTheme: text field has a light rim', () {
    final border = buildAppTheme().inputDecorationTheme.enabledBorder!;
    expect(border.borderSide.color, const Color(0xFFE3E6EC));
  });

  testWidgets('buildAppTheme: primary button is a pill 56 high', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(
          body: FilledButton(onPressed: () {}, child: const Text('Войти')),
        ),
      ),
    );
    expect(tester.getSize(find.byType(FilledButton)).height, 56);
    final shape = buildAppTheme().filledButtonTheme.style!.shape!.resolve({});
    expect(shape, isA<StadiumBorder>());
  });

  test('buildAppTheme: tab indicator', () {
    final light = buildAppTheme();
    final dark = buildAppTheme(brightness: Brightness.dark);
    expect(light.navigationBarTheme.indicatorColor, const Color(0xFFFFFFFF));
    expect(dark.navigationBarTheme.indicatorColor, const Color(0xFF4A3D33));
  });

  test('buildAppTheme: message text uses the body font', () {
    for (final brightness in Brightness.values) {
      final theme = buildAppTheme(brightness: brightness);
      final style = theme.snackBarTheme.contentTextStyle!;
      expect(style.fontFamily, isNotNull);
      expect(style.fontFamily, theme.textTheme.bodyLarge!.fontFamily);
      expect(style.fontSize, 16);
    }
  });
}
