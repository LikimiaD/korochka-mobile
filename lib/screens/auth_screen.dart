import 'package:korochka/data/bakery_store.dart';
import 'package:korochka/data/validation.dart';
import 'package:korochka/screens/customer_home.dart';
import 'package:korochka/screens/staff_home.dart';
import 'package:korochka/theme.dart';
import 'package:korochka/widgets/app_logo.dart';
import 'package:korochka/widgets/glass_panel.dart';
import 'package:korochka/widgets/glow_background.dart';
import 'package:material_ui/material_ui.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key, required this.store});

  final BakeryStore store;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool _isRegistration = false;
  String _name = '';
  String _phone = '';
  String _password = '';
  String? _nameError;
  String? _phoneError;
  String? _passwordError;

  void _changeMode(bool isRegistration) {
    setState(() {
      _isRegistration = isRegistration;
      _nameError = null;
      _phoneError = null;
      _passwordError = null;
    });
  }

  void _submitForm() {
    if (_isRegistration) {
      _registerAccount();
    } else {
      _loginAccount();
    }
  }

  void _registerAccount() {
    setState(() {
      _nameError = null;
      _phoneError = null;
      _passwordError = null;
      if (!isValidName(_name)) {
        _nameError = 'Введите имя (минимум 2 буквы)';
      }
      if (normalizePhone(_phone) == null) {
        _phoneError = 'Введите телефон в формате +7 900 123-45-67';
      }
      if (!isValidPassword(_password)) {
        _passwordError = 'Пароль — минимум 4 символа';
      }
    });
    if (_nameError != null || _phoneError != null || _passwordError != null) {
      return;
    }
    final result = widget.store.registerAccount(
      name: _name,
      phone: _phone,
      password: _password,
    );
    switch (result) {
      case RegisterResult.success:
        _openHome();
      case RegisterResult.closed:
        setState(() => _phoneError = 'Регистрация сейчас закрыта');
      case RegisterResult.phoneTaken:
        setState(() => _phoneError = 'Этот телефон уже зарегистрирован');
      case RegisterResult.invalidName:
        setState(() => _nameError = 'Введите имя (минимум 2 буквы)');
      case RegisterResult.invalidPhone:
        setState(
          () => _phoneError = 'Введите телефон в формате +7 900 123-45-67',
        );
      case RegisterResult.invalidPassword:
        setState(() => _passwordError = 'Пароль — минимум 4 символа');
    }
  }

  void _loginAccount() {
    final loggedIn = widget.store.loginAccount(
      phone: _phone,
      password: _password,
    );
    if (!loggedIn) {
      setState(() {
        _passwordError = 'Неверный телефон или пароль';
      });
      return;
    }
    _openHome();
  }

  void _openHome() {
    final account = widget.store.currentAccount;
    Widget home = CustomerHome(store: widget.store);
    if (account != null && account.isStaff) {
      home = StaffHome(store: widget.store);
    }
    Navigator.pushReplacement(
      context,
      MaterialPageRoute<void>(builder: (context) => home),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GlowBackground(
        glow: const Alignment(0, -0.7),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.l),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.xl,
              children: [
                const AppLogo(),
                GlassPanel(radius: AppRadius.sheet, child: _buildForm()),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.store.isRegistrationOpen) _buildModeSwitch(),
        if (widget.store.isRegistrationOpen)
          const SizedBox(height: AppSpacing.l),
        ..._buildFields(),
        const SizedBox(height: AppSpacing.s),
        FilledButton(
          key: const Key('auth_submit'),
          onPressed: _submitForm,
          child: Text(_isRegistration ? 'Зарегистрироваться' : 'Войти'),
        ),
      ],
    );
  }

  Widget _buildModeSwitch() {
    return SegmentedButton(
      showSelectedIcon: false,
      segments: const [
        ButtonSegment(value: false, label: Text('Вход')),
        ButtonSegment(value: true, label: Text('Регистрация')),
      ],
      selected: {_isRegistration},
      onSelectionChanged: (selection) => _changeMode(selection.first),
    );
  }

  List<Widget> _buildFields() {
    return [
      if (_isRegistration) _buildLabel('Имя'),
      if (_isRegistration)
        TextField(
          key: const Key('name_field'),
          decoration: InputDecoration(errorText: _nameError),
          onChanged: (value) => _name = value,
        ),
      if (_isRegistration) const SizedBox(height: AppSpacing.m),
      _buildLabel('Телефон'),
      TextField(
        key: const Key('phone_field'),
        keyboardType: TextInputType.phone,
        decoration: InputDecoration(
          hintText: '+7 900 123-45-67',
          errorText: _phoneError,
        ),
        onChanged: (value) => _phone = value,
      ),
      const SizedBox(height: AppSpacing.m),
      _buildLabel('Пароль'),
      TextField(
        key: const Key('password_field'),
        obscureText: true,
        decoration: InputDecoration(errorText: _passwordError),
        onChanged: (value) => _password = value,
      ),
      const SizedBox(height: AppSpacing.m),
    ];
  }

  Widget _buildLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(
        left: AppSpacing.xs,
        bottom: AppSpacing.xs,
      ),
      child: Text(label, style: Theme.of(context).textTheme.labelLarge),
    );
  }
}
