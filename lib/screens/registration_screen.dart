import 'package:material_ui/material_ui.dart';

import 'screen_widgets.dart';

class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({super.key});

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  final _form = GlobalKey<FormState>();
  String _name = '';
  String _password = '';

  void _register() {
    if (!_form.currentState!.validate()) return;
    _form.currentState!.save();
    Navigator.of(context).pop(_name);
  }

  @override
  Widget build(BuildContext context) => OperatorPage(
    title: 'Register operator',
    description: 'Enter a sample name, contact number, and password to preview operator registration.',
    back: true,
    footer: Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        const Text('Already registered?', style: labelStyle),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Operator sign in'),
        ),
      ],
    ),
    child: Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          OperatorField(
            label: 'Full name',
            hint: 'Enter full name',
            icon: Icons.person_outline,
            capitalization: TextCapitalization.words,
            onSaved: (value) => _name = value!.trim(),
          ),
          const SizedBox(height: 12),
          OperatorField(
            label: 'Contact number',
            hint: '+63 917 000 0000',
            icon: Icons.smartphone,
            keyboard: TextInputType.phone,
            numericStyle: true,
            validator: (value) =>
                RegExp(r'^\+?[0-9 ()-]+$').hasMatch(value?.trim() ?? '') &&
                    (value ?? '').replaceAll(RegExp(r'\D'), '').length >= 7
                ? null
                : 'Enter a valid contact number',
          ),
          const SizedBox(height: 12),
          OperatorField(
            label: 'Password',
            hint: 'Minimum 8 characters',
            icon: Icons.lock_outline,
            password: true,
            validator: newPassword,
            onChanged: (value) => _password = value,
          ),
          const SizedBox(height: 12),
          OperatorField(
            label: 'Confirm password',
            hint: 'Re-enter your password',
            icon: Icons.lock_outline,
            password: true,
            validator: (value) =>
                requiredField(value) ??
                (value == _password ? null : 'Passwords do not match.'),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _register,
            iconAlignment: IconAlignment.end,
            icon: const Icon(Icons.person_add_outlined, size: 18),
            label: const Text('Create account'),
          ),
        ],
      ),
    ),
  );
}
