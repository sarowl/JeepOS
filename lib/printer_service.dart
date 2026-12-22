import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class PrinterDevice {
  const PrinterDevice(this.id, this.name);

  final String id;
  final String name;
}

class PrinterService {
  const PrinterService();

  static const _channel = MethodChannel('jeepos/printer');

  bool get isSupported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  Future<List<PrinterDevice>> listPrinters() async {
    final devices = await _channel.invokeListMethod<Map<Object?, Object?>>(
      'listPrinters',
    );
    return [
      for (final device in devices ?? const [])
        PrinterDevice(device['id'] as String, device['name'] as String),
    ];
  }

  Future<void> printToDevice(PrinterDevice printer) {
    return _channel.invokeMethod<void>('printRaw', {
      'printer': printer.id,
      'bytes': _testReceipt(),
    });
  }
}

Uint8List _testReceipt() {
  return Uint8List.fromList([
    0x1b, 0x40, // Initialize.
    0x1b, 0x61, 0x01, // Center.
    0x1b, 0x45, 0x01, // Emphasized on.
    ...'JEEPOS\n'.codeUnits,
    0x1b, 0x45, 0x00, // Emphasized off.
    ...'ESC/POS TEST PRINT\n'.codeUnits,
    0x1b, 0x61, 0x00, // Left align.
    ...'------------------------\n'.codeUnits,
    ...'This line is left aligned.\n'.codeUnits,
    0x1b, 0x45, 0x01,
    ...'This line is bold.\n'.codeUnits,
    0x1b, 0x45, 0x00,
    ...'------------------------\n'.codeUnits,
    0x1b, 0x64, 0x03, // Feed three lines.
  ]);
}
