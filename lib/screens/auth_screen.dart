import 'package:korochka/data/bakery_store.dart';
import 'package:korochka/data/validation.dart';
import 'package:korochka/screens/customer_home.dart';
import 'package:korochka/screens/staff_home.dart';
import 'package:korochka/theme.dart';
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
    final registered = widget.store.registerAccount(
      name: _name,
      phone: _phone,
      password: _password,
    );
    if (!registered) {
      setState(() {
        _phoneError = 'Этот телефон уже зарегистрирован';
      });
      return;
    }
    _openHome();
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
      MaterialPageRoute(builder: (context) => home),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.l),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: AppSpacing.xl),
              const Icon(
                Icons.bakery_dining,
                size: 64,
                color: AppColors.textMuted,
              ),
              const Text(
                'Корочка',
                textAlign: TextAlign.center,
                style: AppTextStyles.screenTitle,
              ),
              const SizedBox(height: AppSpacing.xl),
              _buildModeSwitch(),
              const SizedBox(height: AppSpacing.xl),
              ..._buildFields(),
              FilledButton(
                key: const Key('auth_submit'),
                onPressed: _submitForm,
                child: Text(_isRegistration ? 'Зарегистрироваться' : 'Войти'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildModeSwitch() {
    return SegmentedButton(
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
      if (_isRegistration)
        TextField(
          key: const Key('name_field'),
          decoration: InputDecoration(labelText: 'Имя', errorText: _nameError),
          onChanged: (value) => _name = value,
        ),
      if (_isRegistration) const SizedBox(height: AppSpacing.l),
      TextField(
        key: const Key('phone_field'),
        keyboardType: TextInputType.phone,
        decoration: InputDecoration(
          labelText: 'Телефон',
          hintText: '+7 900 123-45-67',
          errorText: _phoneError,
        ),
        onChanged: (value) => _phone = value,
      ),
      const SizedBox(height: AppSpacing.l),
      TextField(
        key: const Key('password_field'),
        obscureText: true,
        decoration: InputDecoration(
          labelText: 'Пароль',
          errorText: _passwordError,
        ),
        onChanged: (value) => _password = value,
      ),
      const SizedBox(height: AppSpacing.xl),
    ];
  }
}
