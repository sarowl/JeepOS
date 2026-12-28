import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../printer_service.dart';
import 'screen_widgets.dart';

class PrinterSettingsScreen extends StatefulWidget {
  const PrinterSettingsScreen({
    super.key,
    required this.operatorId,
    this.initialPrinter,
  });

  final String operatorId;
  final PrinterDevice? initialPrinter;

  @override
  State<PrinterSettingsScreen> createState() => _PrinterSettingsScreenState();
}

class _PrinterSettingsScreenState extends State<PrinterSettingsScreen> {
  final _service = const PrinterService();
  late PrinterDevice? _selected = widget.initialPrinter;
  List<PrinterDevice> _devices = [];
  bool _scanning = false;
  bool _printing = false;
  bool _failed = false;
  String? _message;

  bool get _busy => _scanning || _printing;

  @override
  void initState() {
    super.initState();
    if (_service.isSupported) _scan();
  }

  Future<void> _scan() async {
    setState(() {
      _scanning = true;
      _message = null;
    });
    try {
      final devices = await _service.listPrinters();
      devices.sort(
        (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
      );
      if (!mounted) return;
      setState(() {
        _devices = devices;
        _selected = devices
            .where((device) => device.id == _selected?.id)
            .firstOrNull;
      });
    } catch (error) {
      _showError(error, 'Could not load paired printers.');
    } finally {
      if (mounted) setState(() => _scanning = false);
    }
  }

  Future<void> _testPrint() async {
    final printer = _selected;
    if (_busy || printer == null) return;
    setState(() {
      _printing = true;
      _message = null;
    });
    try {
      await _service.printToDevice(printer);
      if (!mounted) return;
      setState(() {
        _failed = false;
        _message = 'Test sent. Check the receipt from ${printer.name}.';
      });
    } catch (error) {
      _showError(error, 'Could not send the test print.');
    } finally {
      if (mounted) setState(() => _printing = false);
    }
  }

  void _showError(Object error, String fallback) {
    if (!mounted) return;
    setState(() {
      _failed = true;
      _message = error is PlatformException
          ? error.message ?? fallback
          : fallback;
    });
  }

  @override
  Widget build(BuildContext context) {
    final printer = _selected;
    final title = Theme.of(context).textTheme.titleMedium;
    final message = _message;
    return MobileFrame(
      width: 520,
      header: ActionBar(
        bottom: false,
        child: Row(
          children: [
            const BackButton(),
            const SizedBox(width: 4),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Printer Settings', style: title),
                  Text(
                    'Jeep OS · ${widget.operatorId}',
                    style: labelStyle.copyWith(color: muted),
                  ),
                ],
              ),
            ),
            Tag(
              printer == null ? 'Disconnected' : 'Selected',
              positive: printer != null,
            ),
          ],
        ),
      ),
      body: ListView(
        padding: pagePadding,
        children: [
          ScreenCard(
            borderColor: primary,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Icon(Icons.print_outlined, color: primary, size: 28),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            printer?.name ?? 'No printer selected',
                            style: title,
                          ),
                          const Text(
                            'Bluetooth thermal printer',
                            style: TextStyle(color: muted),
                          ),
                        ],
                      ),
                    ),
                    if (printer != null) const Tag('Paired', positive: true),
                  ],
                ),
                const SizedBox(height: 12),
                ScreenCard(
                  color: panel,
                  padding: const EdgeInsets.all(10),
                  child: Wrap(
                    spacing: 16,
                    runSpacing: 8,
                    children: [
                      const _PrinterDetail('Battery', '—'),
                      const _PrinterDetail('Paper roll', '—'),
                      _PrinterDetail('Address', printer?.id ?? '—'),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    FilledButton.tonalIcon(
                      onPressed: _busy || printer == null ? null : _testPrint,
                      icon: const Icon(Icons.receipt_long_outlined, size: 18),
                      label: Text(_printing ? 'Sending…' : 'Test print'),
                    ),
                    OutlinedButton.icon(
                      onPressed: _busy || printer == null
                          ? null
                          : () => setState(() {
                              _selected = null;
                              _message = null;
                            }),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Theme.of(context).colorScheme.error,
                      ),
                      icon: const Icon(Icons.bluetooth_disabled, size: 18),
                      label: const Text('Disconnect'),
                    ),
                  ],
                ),
                if (message != null) ...[
                  const SizedBox(height: 12),
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      message,
                      style: TextStyle(
                        color: _failed
                            ? Theme.of(context).colorScheme.error
                            : green,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: Text('Paired printers', style: title)),
              TextButton.icon(
                onPressed: _service.isSupported && !_busy ? _scan : null,
                icon: const Icon(Icons.bluetooth_searching, size: 18),
                label: const Text('Scan'),
              ),
            ],
          ),
          if (_scanning)
            const LinearProgressIndicator(
              semanticsLabel: 'Loading paired printers',
            )
          else if (!_service.isSupported)
            const Text(
              'Open Jeep OS on Android to connect to a Bluetooth printer.',
            )
          else if (_devices.isEmpty)
            const Text(
              'Pair a printer in Android Bluetooth settings, then scan again.',
            ),
          for (final device in _devices.where(
            (device) => device.id != printer?.id,
          )) ...[
            ScreenCard(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  const Icon(Icons.bluetooth, color: primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(device.name, style: title),
                        Text(
                          device.id,
                          style: mono.copyWith(fontSize: 12, color: muted),
                        ),
                      ],
                    ),
                  ),
                  OutlinedButton(
                    onPressed: _busy
                        ? null
                        : () => setState(() {
                            _selected = device;
                            _message = null;
                          }),
                    child: const Text('Connect'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
          ],
        ],
      ),
      footer: ActionBar(
        child: FilledButton.icon(
          onPressed: _busy
              ? null
              : () => Navigator.of(context).pop((printer: printer)),
          icon: const Icon(Icons.check, size: 18),
          label: const Text('Save & return to ticketing'),
        ),
      ),
    );
  }
}

class _PrinterDetail extends StatelessWidget {
  const _PrinterDetail(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: labelStyle.copyWith(color: muted)),
      Text(value, style: mono.copyWith(fontSize: 12)),
    ],
  );
}
