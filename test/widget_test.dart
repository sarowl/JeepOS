import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jeepos/main.dart';
import 'package:jeepos/printer_service.dart';

void main() {
  testWidgets('Selects a paired Android printer and sends a raw test receipt', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    const channel = MethodChannel('jeepos/printer');
    final calls = <MethodCall>[];
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      if (call.method == 'listPrinters') {
        return [
          {'id': 'receipt', 'name': 'Thermal Printer'},
        ];
      }
      return null;
    });
    addTearDown(() {
      messenger.setMockMethodCallHandler(channel, null);
      debugDefaultTargetPlatformOverride = null;
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    final testPrint = find.widgetWithText(FilledButton, 'Test print');
    expect(tester.widget<FilledButton>(testPrint).onPressed, isNull);

    await tester.tap(find.byType(DropdownButtonFormField<PrinterDevice>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Thermal Printer').last);
    await tester.pumpAndSettle();
    await tester.tap(testPrint);
    await tester.pumpAndSettle();

    expect(calls.map((call) => call.method), ['listPrinters', 'printRaw']);
    final arguments = calls.last.arguments as Map;
    expect(arguments['printer'], 'receipt');
    final bytes = arguments['bytes'] as Uint8List;
    expect(bytes.take(5), [0x1b, 0x40, 0x1b, 0x61, 0x01]);
    expect(String.fromCharCodes(bytes), contains('ESC/POS TEST PRINT'));
    expect(bytes.sublist(bytes.length - 3), [0x1b, 0x64, 0x03]);
    expect(find.textContaining('Test sent.'), findsOneWidget);
  });
}
