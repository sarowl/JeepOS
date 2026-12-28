import 'package:material_ui/material_ui.dart';

import 'screen_widgets.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key, this.initialOperatorId = ''});

  final String initialOperatorId;

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _request = GlobalKey<FormState>();
  final _reset = GlobalKey<FormState>();
  late String _operatorId = widget.initialOperatorId;
  String _password = '';
  bool _requested = false;

  void _requestReset() {
    if (!_request.currentState!.validate()) return;
    _request.currentState!.save();
    setState(() => _requested = true);
  }

  void _completeReset() {
    if (!_reset.currentState!.validate()) return;
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    messenger.showSnackBar(
      const SnackBar(content: Text('Password reset preview complete.')),
    );
  }

  @override
  Widget build(BuildContext context) => OperatorPage(
    title: 'Reset operator password',
    description: 'Enter a sample conductor or operator ID to preview the fleet dispatch password reset.',
    back: true,
    footer: Column(
      children: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Return to operator sign in'),
        ),
        const Text(
          'Locked out? Contact fleet dispatch supervisor',
          textAlign: TextAlign.center,
          style: labelStyle,
        ),
      ],
    ),
    child: _requested ? _resetForm() : _requestForm(),
  );

  Widget _requestForm() => Form(
    key: _request,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OperatorField(
          label: 'Conductor / Operator ID',
          hint: 'OP-8421',
          icon: Icons.badge_outlined,
          initialValue: _operatorId,
          onSaved: (value) => _operatorId = value!.trim(),
          numericStyle: true,
        ),
        const SizedBox(height: 8),
        const Text(
          'Fleet dispatch verifies operator IDs before resetting passwords.',
          style: TextStyle(color: muted, fontSize: 12),
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: _requestReset,
          iconAlignment: IconAlignment.end,
          icon: const Icon(Icons.notifications_active_outlined, size: 18),
          label: const Text('Request dispatch reset'),
        ),
      ],
    ),
  );

  Widget _resetForm() => Form(
    key: _reset,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ScreenCard(
          color: greenTint,
          child: Text(
            'Reset preview ready for $_operatorId',
            style: const TextStyle(color: green),
          ),
        ),
        const SizedBox(height: 12),
        OperatorField(
          label: 'New password',
          hint: 'Minimum 8 characters',
          icon: Icons.lock_outline,
          password: true,
          validator: newPassword,
          onChanged: (value) => _password = value,
        ),
        const SizedBox(height: 12),
        OperatorField(
          label: 'Confirm new password',
          hint: 'Re-enter new password',
          icon: Icons.lock_outline,
          password: true,
          validator: (value) =>
              requiredField(value) ??
              (value == _password ? null : 'Passwords do not match.'),
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: _completeReset,
          iconAlignment: IconAlignment.end,
          icon: const Icon(Icons.check_circle_outline, size: 18),
          label: const Text('Complete password reset'),
        ),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          children: [
            TextButton(
              onPressed: () => setState(() {
                _password = '';
                _requested = false;
              }),
              child: const Text('Use a different ID'),
            ),
            TextButton(
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Dispatch request preview repeated.'),
                ),
              ),
              child: const Text('Ping dispatch again'),
            ),
          ],
        ),
      ],
    ),
  );
}
