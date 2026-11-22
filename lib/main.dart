import 'package:korochka/data/bakery_store.dart';
import 'package:korochka/screens/auth_screen.dart';
import 'package:korochka/theme.dart';
import 'package:material_ui/material_ui.dart';

const double phoneMaxWidth = 480;

void main() => runApp(KorochkaApp(store: BakeryStore()));

class KorochkaApp extends StatelessWidget {
  const KorochkaApp({super.key, required this.store});

  final BakeryStore store;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Корочка',
      theme: buildAppTheme(),
      debugShowCheckedModeBanner: false,
      builder: (context, child) {
        return ColoredBox(
          color: Theme.of(context).colorScheme.surface,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: phoneMaxWidth),
              child: child,
            ),
          ),
        );
      },
      home: AuthScreen(store: store),
    );
  }
}
