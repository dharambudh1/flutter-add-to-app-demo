// The widget-test API builds and inspects Flutter UI without starting a device.
import 'package:flutter_test/flutter_test.dart';

// Import the same root widget that runs in the standalone module.
import 'package:flutter_module/main.dart';

// The test runner calls main to register the smoke test.
void main() {
  testWidgets('renders the standalone module', (WidgetTester tester) async {
    // Pump the root and await the first frame before checking the widget tree.
    await tester.pumpWidget(const FlutterModuleApp());

    // One match confirms the module built its startup screen.
    expect(find.text('Flutter module'), findsOneWidget);
  });
}
