import 'package:material_ui/material_ui.dart';

import '../ticketing.dart';
import 'screen_widgets.dart';
import 'ticketing_screen.dart';

class ShiftSetupScreen extends StatefulWidget {
  const ShiftSetupScreen({super.key, required this.operatorId, this.conductor});

  final String operatorId;
  final String? conductor;

  @override
  State<ShiftSetupScreen> createState() => _ShiftSetupScreenState();
}

class _ShiftSetupScreenState extends State<ShiftSetupScreen> {
  final _form = GlobalKey<FormState>();
  String _driver = '';
  String _conductor = '';
  String _plate = '';
  BusRoute _route = busRoutes.first;

  void _proceed() {
    if (!_form.currentState!.validate()) return;
    _form.currentState!.save();
    FocusScope.of(context).unfocus();
    final shift = Shift(
      operatorId: widget.operatorId,
      driver: _driver,
      conductor: _conductor,
      plate: _plate,
      route: _route,
    );
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => TicketingScreen(shift: shift)),
    );
  }

  @override
  Widget build(BuildContext context) => OperatorPage(
    title: 'Set up your shift',
    description: 'Confirm the driver, conductor, vehicle plate number, and assigned route before issuing tickets.',
    tag: 'SHIFT SETUP',
    back: true,
    child: Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          OperatorField(
            label: 'Driver name',
            hint: 'Enter driver name',
            icon: Icons.person_outline,
            capitalization: TextCapitalization.words,
            onSaved: (value) => _driver = value!.trim(),
          ),
          const SizedBox(height: 12),
          OperatorField(
            label: 'Conductor name',
            hint: 'Enter conductor name',
            icon: Icons.confirmation_number_outlined,
            initialValue: widget.conductor,
            capitalization: TextCapitalization.words,
            onSaved: (value) => _conductor = value!.trim(),
          ),
          const SizedBox(height: 12),
          OperatorField(
            label: 'Vehicle plate number',
            hint: 'e.g. NAA 4821',
            icon: Icons.directions_bus_outlined,
            numericStyle: true,
            capitalization: TextCapitalization.characters,
            onSaved: (value) => _plate = value!.trim().toUpperCase(),
          ),
          const SizedBox(height: 12),
          const Text('Route', style: labelStyle),
          const SizedBox(height: 6),
          DropdownButtonFormField<BusRoute>(
            initialValue: _route,
            isExpanded: true,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.alt_route, size: 20),
            ),
            items: [
              for (final route in busRoutes)
                DropdownMenuItem(
                  value: route,
                  child: Text(route.label, overflow: TextOverflow.ellipsis),
                ),
            ],
            onChanged: (route) => setState(() => _route = route!),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _proceed,
            iconAlignment: IconAlignment.end,
            icon: const Icon(Icons.arrow_forward, size: 18),
            label: const Text('Proceed to ticketing'),
          ),
        ],
      ),
    ),
  );
}
