import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'screen_widgets.dart';

class LoadingScreen extends StatefulWidget {
  const LoadingScreen({super.key});

  @override
  State<LoadingScreen> createState() => _LoadingScreenState();
}

class _LoadingScreenState extends State<LoadingScreen> {
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 1200), () {
      if (mounted) Navigator.of(context).pushReplacementNamed('/login');
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MobileFrame(
    body: Center(
      child: SingleChildScrollView(
        padding: pagePadding,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 320),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const BusMark(size: 80),
              const SizedBox(height: 24),
              const Text('Jeep OS', style: displayStyle),
              const SizedBox(height: 8),
              const Text(
                'Mobile POS ticketing for conductors with portable thermal printer support.',
                textAlign: TextAlign.center,
                style: TextStyle(color: muted, fontSize: 15),
              ),
            ],
          ),
        ),
      ),
    ),
    footer: const Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, 32),
      child: Column(
        children: [
          SizedBox.square(
            dimension: 28,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              semanticsLabel: 'Loading',
            ),
          ),
          SizedBox(height: 10),
          Text('Loading KM fare matrix…', style: labelStyle),
          SizedBox(height: 16),
          Text(
            'Conductor Mobile POS · Portable Thermal Printer',
            textAlign: TextAlign.center,
            style: labelStyle,
          ),
        ],
      ),
    ),
  );
}
