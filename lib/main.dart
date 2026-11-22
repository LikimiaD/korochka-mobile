import 'package:korochka/data/bakery_store.dart';
import 'package:korochka/screens/auth_screen.dart';
import 'package:korochka/theme.dart';
import 'package:material_ui/material_ui.dart';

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
      home: AuthScreen(store: store),
    );
  }
}
