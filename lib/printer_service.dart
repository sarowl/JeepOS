import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'ticketing.dart';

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
    return _print(printer, _testReceipt());
  }

  Future<void> printTicket(
    PrinterDevice printer,
    Shift shift,
    Trip trip,
    int receipt,
    DateTime time,
  ) {
    final body = [
      'Ticket #$receipt',
      time.toIso8601String().substring(0, 16).replaceFirst('T', ' '),
      'Route: ${shift.route.code}  Plate: ${shift.plate}',
      'Operator: ${shift.operatorId}',
      'Driver: ${shift.driver}',
      'Conductor: ${shift.conductor}',
      '',
      'From: ${trip.boarding.name}',
      'To: ${trip.destination.name}',
      'Distance: ${kilometers(trip.distance)}',
      'Fare type: ${trip.discount.label}',
    ].map(_printableText).join('\n');
    final fare = pesos(trip.fare).substring(1);
    return _print(
      printer,
      Uint8List.fromList([
        0x1b, 0x40, // Initialize.
        0x1b, 0x61, 0x01, // Center.
        0x1b, 0x45, 0x01, // Emphasized on.
        ...'JEEPOS\n'.codeUnits,
        0x1b, 0x45, 0x00, // Emphasized off.
        0x1b, 0x61, 0x00, // Left align.
        ...'$body\n'.codeUnits,
        0x1b, 0x45, 0x01,
        ...'CASH PHP $fare\n'.codeUnits,
        0x1b, 0x45, 0x00,
        0x1b, 0x64, 0x03, // Feed three lines.
      ]),
    );
  }

  Future<void> _print(PrinterDevice printer, Uint8List bytes) {
    return _channel.invokeMethod<void>('printRaw', {
      'printer': printer.id,
      'bytes': bytes,
    });
  }
}

// Keep operator input from introducing control bytes into the ESC/POS stream.
String _printableText(String text) => text
    .replaceAll('ñ', 'n')
    .replaceAll('Ñ', 'N')
    .replaceAll(RegExp(r'[\x00-\x1f\x7f]'), ' ')
    .replaceAll(RegExp(r'[^\x20-\x7e]', unicode: true), '?');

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
