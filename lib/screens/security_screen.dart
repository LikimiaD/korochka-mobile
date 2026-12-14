import 'package:korochka/data/bakery_store.dart';
import 'package:korochka/data/validation.dart';
import 'package:korochka/theme.dart';
import 'package:korochka/widgets/glass_icon_button.dart';
import 'package:korochka/widgets/glow_background.dart';
import 'package:material_ui/material_ui.dart';

class SecurityScreen extends StatefulWidget {
  const SecurityScreen({super.key, required this.store});

  final BakeryStore store;

  @override
  State<SecurityScreen> createState() => _SecurityScreenState();
}

class _SecurityScreenState extends State<SecurityScreen> {
  String _current = '';
  String _next = '';
  String _repeat = '';
  String? _currentError;
  String? _nextError;
  String? _repeatError;

  void _changePassword() {
    setState(() {
      _currentError = null;
      _nextError = null;
      _repeatError = null;
      if (!widget.store.checkPassword(_current)) {
        _currentError = 'Неверный пароль';
      }
      if (!isValidPassword(_next)) {
        _nextError = 'Пароль — минимум 4 символа';
      }
      if (_repeat != _next) {
        _repeatError = 'Пароли не совпадают';
      }
    });
    if (_currentError != null || _nextError != null || _repeatError != null) {
      return;
    }
    final changed = widget.store.changePassword(current: _current, next: _next);
    if (!changed) {
      setState(() => _currentError = 'Неверный пароль');
      return;
    }
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Пароль изменён')));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        leading: Center(
          child: GlassIconButton(
            icon: Icons.arrow_back_ios_new,
            tooltip: 'Назад',
            onPressed: () => Navigator.pop(context),
          ),
        ),
        title: const Text('Безопасность'),
      ),
      body: GlowBackground(
        glow: const Alignment(0, 0.2),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.l),
          child: ListView(
            children: [
              Text('Смена пароля', style: text.titleLarge),
              const SizedBox(height: AppSpacing.m),
              ..._buildField(
                label: 'Текущий пароль',
                key: const Key('current_password_field'),
                error: _currentError,
                onChanged: (value) => _current = value,
              ),
              ..._buildField(
                label: 'Новый пароль',
                key: const Key('new_password_field'),
                error: _nextError,
                onChanged: (value) => _next = value,
              ),
              ..._buildField(
                label: 'Повторите пароль',
                key: const Key('repeat_password_field'),
                error: _repeatError,
                onChanged: (value) => _repeat = value,
              ),
              const SizedBox(height: AppSpacing.s),
              FilledButton(
                key: const Key('change_password'),
                onPressed: _changePassword,
                child: const Text('Сменить пароль'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildField({
    required String label,
    required Key key,
    required String? error,
    required ValueChanged<String> onChanged,
  }) {
    return [
      Padding(
        padding: const EdgeInsets.only(
          left: AppSpacing.xs,
          bottom: AppSpacing.xs,
        ),
        child: Text(label, style: Theme.of(context).textTheme.labelLarge),
      ),
      TextField(
        key: key,
        obscureText: true,
        decoration: InputDecoration(errorText: error),
        onChanged: onChanged,
      ),
      const SizedBox(height: AppSpacing.m),
    ];
  }
}
