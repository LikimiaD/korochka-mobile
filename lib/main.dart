import 'dart:ui';

import 'package:korochka/data/bakery_store.dart';
import 'package:korochka/screens/auth_screen.dart';
import 'package:korochka/theme.dart';
import 'package:material_ui/material_ui.dart';

const double phoneMaxWidth = 480;
const bool isRegistrationOpen = bool.fromEnvironment(
  'REGISTRATION',
  defaultValue: true,
);

void main() {
  runApp(
    KorochkaApp(store: BakeryStore(isRegistrationOpen: isRegistrationOpen)),
  );
}

class KorochkaApp extends StatelessWidget {
  const KorochkaApp({super.key, required this.store});

  final BakeryStore store;

  @override
  Widget build(BuildContext context) {
    final lightTheme = buildAppTheme();
    final darkTheme = buildAppTheme(brightness: Brightness.dark);
    return ListenableBuilder(
      listenable: store,
      builder: (context, child) => MaterialApp(
        title: 'Корочка',
        theme: lightTheme,
        darkTheme: darkTheme,
        themeMode: store.themeMode,
        debugShowCheckedModeBanner: false,
        scrollBehavior: const MaterialScrollBehavior().copyWith(
          dragDevices: PointerDeviceKind.values.toSet(),
        ),
        builder: _buildPhoneFrame,
        home: AuthScreen(store: store),
      ),
    );
  }

  Widget _buildPhoneFrame(BuildContext context, Widget? child) {
    return ColoredBox(
      color: Theme.of(context).colorScheme.surface,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: phoneMaxWidth),
          child: child,
        ),
      ),
    );
  }
}
