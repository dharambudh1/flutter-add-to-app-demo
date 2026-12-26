// The widget-test API builds and inspects Flutter UI without starting a device.
import 'package:flutter_test/flutter_test.dart';
// Material supplies the input and button types the test looks up.
import 'package:material_ui/material_ui.dart';

// Import the same root widget that runs in the standalone module and native hosts.
import 'package:flutter_module/main.dart';

// The test runner calls main to register the smoke test.
void main() {
  testWidgets('renders one editable standalone message form', (
    WidgetTester tester,
  ) async {
    // Pump the root and await the first frame before checking the widget tree.
    await tester.pumpWidget(const FlutterModuleApp());

    // The instructions, text field, and action are present at startup.
    expect(
      find.text('Enter or modify the message to send back to Native.'),
      findsOneWidget,
    );
    final field = find.byType(TextField);
    expect(field, findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Send to Native'), findsOneWidget);

    // Enter text through the same editing interface used by an on-screen keyboard.
    await tester.enterText(field, 'Hello from Flutter');
    expect(
      tester.widget<TextField>(field).controller?.text,
      'Hello from Flutter',
    );
  });
}
