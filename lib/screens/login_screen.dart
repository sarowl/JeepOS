import 'package:material_ui/material_ui.dart';

import 'forgot_password_screen.dart';
import 'registration_screen.dart';
import 'screen_widgets.dart';
import 'shift_setup_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  String _operatorId = '';
  String? _conductor;

  void _startShift() {
    if (!_form.currentState!.validate()) return;
    _form.currentState!.save();
    FocusScope.of(context).unfocus();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            ShiftSetupScreen(operatorId: _operatorId, conductor: _conductor),
      ),
    );
  }

  Future<void> _register() async {
    final name = await Navigator.of(context).push(
      MaterialPageRoute<String>(builder: (_) => const RegistrationScreen()),
    );
    if (!mounted || name == null) return;
    _conductor = name;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Registration preview complete for $name.')),
    );
  }

  void _forgotPassword() {
    _form.currentState!.save();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ForgotPasswordScreen(initialOperatorId: _operatorId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => OperatorPage(
    title: 'Operator sign in',
    description: 'Sign in with your operator ID to open a shift, connect your portable thermal printer, and issue KM-based tickets.',
    footer: Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        const Text('New operator?', style: labelStyle),
        TextButton(onPressed: _register, child: const Text('Create account')),
      ],
    ),
    child: Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          OperatorField(
            label: 'Conductor / Operator ID',
            hint: 'OP-8421',
            icon: Icons.badge_outlined,
            numericStyle: true,
            onSaved: (value) => _operatorId = value!.trim(),
          ),
          const SizedBox(height: 8),
          OperatorField(
            label: 'Password',
            hint: 'Enter your password',
            icon: Icons.lock_outline,
            password: true,
            trailing: TextButton(
              onPressed: _forgotPassword,
              child: const Text('Forgot password?'),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _startShift,
            iconAlignment: IconAlignment.end,
            icon: const Icon(Icons.arrow_forward, size: 18),
            label: const Text('Start POS Shift'),
          ),
          const SizedBox(height: 8),
          const Text(
            'Demo sign-in · use sample credentials',
            style: TextStyle(color: muted, fontSize: 12),
          ),
        ],
      ),
    ),
  );
}
