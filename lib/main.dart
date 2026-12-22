import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'printer_service.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'JeepOS Printer Setup',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff176052)),
        scaffoldBackgroundColor: const Color(0xfff5f7f5),
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
        ),
      ),
      home: const PrinterSetup(),
    );
  }
}

class PrinterSetup extends StatefulWidget {
  const PrinterSetup({super.key});

  @override
  State<PrinterSetup> createState() => _PrinterSetupState();
}

class _PrinterSetupState extends State<PrinterSetup> {
  final _service = const PrinterService();
  List<PrinterDevice> _printers = [];
  PrinterDevice? _printer;
  bool _loading = false;
  bool _sending = false;
  bool _failed = false;
  String? _status;

  @override
  void initState() {
    super.initState();
    if (_service.isSupported) _loadPrinters();
  }

  Future<void> _loadPrinters() async {
    if (_loading || _sending) return;
    setState(() {
      _loading = true;
      _status = null;
    });
    try {
      final printers = await _service.listPrinters();
      printers.sort(
        (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
      );
      if (!mounted) return;
      setState(() {
        _printers = printers;
        final previousId = _printer?.id;
        _printer = printers
            .where((printer) => printer.id == previousId)
            .firstOrNull;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _printers = [];
        _printer = null;
        _failed = true;
        _status = _errorMessage(error);
      });
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _testPrint() async {
    final printer = _printer;
    if (_loading || _sending || printer == null) return;
    setState(() {
      _sending = true;
      _status = null;
    });

    try {
      await _service.printToDevice(printer);
      if (!mounted) return;
      setState(() {
        _failed = false;
        _status = 'Test sent. Check the paper for a centered heading and a bold sample line.';
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _failed = true;
        _status = _errorMessage(error);
      });
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  String _errorMessage(Object error) {
    if (error is PlatformException) return error.message ?? error.code;
    return 'Could not send the test. Check the Bluetooth connection, then try again.';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: colors.surface,
        title: Text(
          'JeepOS',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 34, 24, 32),
            children: [
              Text(
                'Printer setup',
                style: theme.textTheme.headlineLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Choose a thermal printer and check how it handles raw ESC/POS commands.',
                style: theme.textTheme.bodyLarge,
              ),
              const SizedBox(height: 28),
              LayoutBuilder(
                builder: (context, constraints) {
                  final settings = _buildSettings(context);
                  const preview = _ReceiptPreview();
                  if (constraints.maxWidth < 720) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [settings, const SizedBox(height: 20), preview],
                    );
                  }
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 3, child: settings),
                      const SizedBox(width: 20),
                      const Expanded(flex: 2, child: preview),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSettings(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final busy = _loading || _sending;
    return _SetupCard(
      title: 'Printer settings',
      icon: Icons.settings_outlined,
      children: [
        if (!_service.isSupported)
          const Text(
            'Open JeepOS on Android to connect to a Bluetooth printer.',
          )
        else ...[
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<PrinterDevice>(
                  key: ValueKey(_printers),
                  initialValue: _printer,
                  decoration: const InputDecoration(
                    labelText: 'Paired Bluetooth printer',
                    floatingLabelBehavior: FloatingLabelBehavior.always,
                  ),
                  isExpanded: true,
                  hint: Text(
                    _loading ? 'Loading printers…' : 'Choose a printer',
                  ),
                  onChanged: busy || _printers.isEmpty
                      ? null
                      : (printer) => setState(() {
                          _printer = printer;
                          _status = null;
                        }),
                  items: [
                    for (final printer in _printers)
                      DropdownMenuItem(
                        value: printer,
                        child: Text(
                          printer.name,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                tooltip: 'Refresh printers',
                onPressed: busy ? null : _loadPrinters,
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'Pair the printer in Android Bluetooth settings, then refresh this list.',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 22),
          FilledButton.icon(
            onPressed: !busy && _printer != null ? _testPrint : null,
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
            ),
            icon: _sending
                ? SizedBox.square(
                    dimension: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: colors.onSurfaceVariant,
                    ),
                  )
                : const Icon(Icons.print_outlined),
            label: Text(_sending ? 'Sending test…' : 'Test print'),
          ),
          if (_status case final status?) ...[
            const SizedBox(height: 16),
            Semantics(
              liveRegion: true,
              child: Text(
                status,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: _failed ? colors.error : colors.primary,
                ),
              ),
            ),
          ],
        ],
      ],
    );
  }
}

class _SetupCard extends StatelessWidget {
  const _SetupCard({
    required this.title,
    required this.icon,
    required this.children,
  });

  final String title;
  final IconData icon;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card.outlined(
      margin: EdgeInsets.zero,
      color: theme.colorScheme.surface,
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(icon, color: theme.colorScheme.primary),
                const SizedBox(width: 10),
                Expanded(child: Text(title, style: theme.textTheme.titleLarge)),
              ],
            ),
            const SizedBox(height: 20),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _ReceiptPreview extends StatelessWidget {
  const _ReceiptPreview();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return _SetupCard(
      title: 'Test receipt',
      icon: Icons.receipt_long_outlined,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: const Color(0xfffffdf3),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xffe6debf)),
          ),
          child: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 20),
            child: DefaultTextStyle(
              style: TextStyle(
                fontFamily: 'monospace',
                fontSize: 13,
                height: 1.5,
                color: Color(0xff262419),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'JEEPOS',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
                  ),
                  Text('ESC/POS TEST PRINT', textAlign: TextAlign.center),
                  Divider(height: 22),
                  Text('This line is left aligned.'),
                  Text(
                    'This line is bold.',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Divider(height: 22),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          'A receipt with the expected alignment and bold text confirms basic ESC/POS support on the selected connection.',
          style: TextStyle(color: colors.onSurfaceVariant),
        ),
      ],
    );
  }
}
