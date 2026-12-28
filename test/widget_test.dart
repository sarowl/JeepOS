import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jeepos/main.dart';
import 'package:jeepos/screens/printer_settings_screen.dart';
import 'package:jeepos/screens/screen_widgets.dart';

void main() {
  const channel = MethodChannel('jeepos/printer');
  final calls = <MethodCall>[];
  var failTicketPrint = false;

  void mockPrinter(WidgetTester tester) {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    calls.clear();
    failTicketPrint = false;
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      if (call.method == 'listPrinters') {
        return [
          {'id': 'receipt', 'name': 'Thermal Printer'},
        ];
      }
      if (failTicketPrint) {
        throw PlatformException(
          code: 'PRINT_FAILED',
          message: 'Printer offline',
        );
      }
      return null;
    });
    addTearDown(() {
      messenger.setMockMethodCallHandler(channel, null);
      debugDefaultTargetPlatformOverride = null;
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
  }

  testWidgets('Selects a paired Android printer and sends a raw test receipt', (
    tester,
  ) async {
    mockPrinter(tester);
    await tester.pumpWidget(
      MaterialApp(
        theme: jeepTheme,
        home: const PrinterSettingsScreen(operatorId: 'OP-8421'),
      ),
    );
    await tester.pumpAndSettle();
    final testPrint = find.widgetWithText(FilledButton, 'Test print');
    expect(tester.widget<FilledButton>(testPrint).onPressed, isNull);

    await tester.tap(find.widgetWithText(OutlinedButton, 'Connect'));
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

  testWidgets('Opens a shift and records a discounted ticket after printing', (
    tester,
  ) async {
    mockPrinter(tester);
    await tester.pumpWidget(const MyApp());
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Forgot password?'));
    await tester.pumpAndSettle();
    expect(find.text('Reset operator password'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Create account'));
    await tester.pumpAndSettle();
    expect(find.text('Register operator'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), 'OP-8421');
    await tester.enterText(find.byType(TextFormField).at(1), 'sample-password');
    await tester.tap(find.text('Start POS Shift'));
    await tester.pumpAndSettle();
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Ramon Villanueva');
    await tester.enterText(fields.at(1), 'Mateo Santos');
    await tester.enterText(fields.at(2), 'naa 4821');
    await tester.tap(find.text('Proceed to ticketing'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Student').first);
    await tester.tap(find.text('Student').first);
    await tester.pumpAndSettle();
    final printTicket = find.text('Print & issue · ₱15.81');
    expect(printTicket, findsOneWidget);
    await tester.tap(printTicket);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(OutlinedButton, 'Connect'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save & return to ticketing'));
    await tester.pumpAndSettle();

    failTicketPrint = true;
    await tester.tap(printTicket);
    await tester.pumpAndSettle();
    expect(find.text('Printer offline'), findsOneWidget);
    expect(find.text('Shift ₱0.00'), findsOneWidget);

    failTicketPrint = false;
    await tester.tap(printTicket);
    await tester.pumpAndSettle();
    expect(find.text('Ticket printed'), findsOneWidget);
    final bytes = (calls.last.arguments as Map)['bytes'] as Uint8List;
    final receipt = String.fromCharCodes(bytes);
    expect(receipt, contains('Ticket #1'));
    expect(receipt, contains('M42  Plate: NAA 4821'));
    expect(receipt, contains('CASH PHP 15.81'));
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.text('Shift ₱15.81'), findsOneWidget);
  });
}
