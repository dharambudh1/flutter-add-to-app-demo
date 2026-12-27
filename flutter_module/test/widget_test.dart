// Completer gives the test control over when the fake host acknowledges the edit.
import 'dart:async';

// Read the simulated platform selected by the widget-test variant.
import 'package:flutter/foundation.dart' show defaultTargetPlatform;
// Platform services let the tests observe demo calls and navigation requests.
import 'package:flutter/services.dart';
// The widget-test API builds and inspects Flutter UI without starting a device.
import 'package:flutter_test/flutter_test.dart';
// Material supplies the input and button types the test looks up.
import 'package:material_ui/material_ui.dart';

// Import the same root widget that runs in the standalone module and native hosts.
import 'package:flutter_module/main.dart';

// Use the same wire name as Android and Dart to intercept calls from the form.
const _testChannel = MethodChannel('com.example.addtoappdemo/messages');

// The test runner calls main to register the smoke test.
void main() {
  testWidgets('populates and edits the same message field', (
    WidgetTester tester,
  ) async {
    // Pump the root and await the first frame before checking the widget tree.
    await tester.pumpWidget(
      const FlutterModuleApp(initialMessage: 'Hello from Native', hosted: true),
    );

    // The instructions, text field, and action are present at startup.
    expect(
      find.text('Enter or modify the message to send back to Native.'),
      findsOneWidget,
    );
    final field = find.byType(TextField);
    expect(field, findsOneWidget);
    // Verify the launch message is already present when the first frame builds.
    expect(
      tester.widget<TextField>(field).controller?.text,
      'Hello from Native',
    );
    expect(find.widgetWithText(FilledButton, 'Send to Native'), findsOneWidget);

    // Enter text through the same editing interface used by an on-screen keyboard.
    await tester.enterText(field, 'Hello from Flutter');
    expect(
      tester.widget<TextField>(field).controller?.text,
      'Hello from Flutter',
    );
  });

  testWidgets('unfocuses on a touch outside and cancels without sending text', (
    WidgetTester tester,
  ) async {
    // Record the host call so an accidental submission cannot pass this test.
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    final calls = <MethodCall>[];
    messenger.setMockMethodCallHandler(_testChannel, (call) async {
      calls.add(call);
      return null;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(_testChannel, null));

    await tester.pumpWidget(
      const FlutterModuleApp(initialMessage: 'Original', hosted: true),
    );
    final field = find.byType(TextField);
    await tester.enterText(field, 'Unsubmitted edit');
    final editable = tester.widget<EditableText>(find.byType(EditableText));
    expect(editable.focusNode.hasFocus, isTrue);
    await tester.tapAt(const Offset(400, 350));
    await tester.pump();
    expect(editable.focusNode.hasFocus, isFalse);

    // Back makes a separate no-argument request to preserve the native field.
    await tester.tap(find.widgetWithText(TextButton, 'Back'));
    await tester.pumpAndSettle();
    expect(calls.single.method, 'cancelVisit');
    expect(calls.single.arguments, isNull);
  });

  testWidgets(
    'waits for the host and uses the platform dismissal owner',
    (WidgetTester tester) async {
      // The mock host holds its reply until the test completes the acknowledgement.
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      final acknowledgement = Completer<void>();
      const editedText = 'Hello from Flutter 👋 — café & tea!';
      var returnCalls = 0;
      var dismissCalls = 0;

      messenger.setMockMethodCallHandler(_testChannel, (MethodCall call) async {
        // Check the codec delivers the entire string, including Unicode and punctuation.
        expect(call.method, 'returnMessage');
        expect(call.arguments, editedText);
        returnCalls++;
        await acknowledgement.future;
        return null;
      });
      messenger.setMockMethodCallHandler(SystemChannels.platform, (
        MethodCall call,
      ) async {
        if (call.method == 'SystemNavigator.pop') dismissCalls++;
        return null;
      });
      // Remove each test handler so the next test starts with an independent messenger state.
      addTearDown(() {
        messenger.setMockMethodCallHandler(_testChannel, null);
        messenger.setMockMethodCallHandler(SystemChannels.platform, null);
      });

      await tester.pumpWidget(
        const FlutterModuleApp(initialMessage: 'Native text', hosted: true),
      );
      await tester.enterText(find.byType(TextField), editedText);
      final sendButton = find.widgetWithText(FilledButton, 'Send to Native');
      await tester.tap(sendButton);
      await tester.pump();

      // While the reply is outstanding, a second tap cannot send another result.
      expect(returnCalls, 1);
      expect(dismissCalls, 0);
      expect(tester.widget<FilledButton>(sendButton).onPressed, isNull);

      // After acceptance, Dart asks Android to close. SwiftUI dismisses its
      // own screen on iOS, so Dart leaves iOS navigation to the host.
      acknowledgement.complete();
      await tester.pumpAndSettle();
      expect(
        dismissCalls,
        defaultTargetPlatform == TargetPlatform.android ? 1 : 0,
      );
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.android,
      TargetPlatform.iOS,
    }),
  );

  testWidgets('keeps the edit when the host rejects the return or is absent', (
    WidgetTester tester,
  ) async {
    // Simulate a native error first, then a missing reply to model standalone use.
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    var dismissCalls = 0;
    messenger.setMockMethodCallHandler(_testChannel, (MethodCall call) async {
      throw PlatformException(code: 'test_rejection');
    });
    messenger.setMockMethodCallHandler(SystemChannels.platform, (
      MethodCall call,
    ) async {
      if (call.method == 'SystemNavigator.pop') dismissCalls++;
      return null;
    });
    addTearDown(() {
      messenger.setMockMethodCallHandler(_testChannel, null);
      messenger.setMockMethodCallHandler(SystemChannels.platform, null);
    });

    const editedText = 'Keep this edit';
    await tester.pumpWidget(
      const FlutterModuleApp(initialMessage: '', hosted: false),
    );
    // The standalone form has no host-owned screen to return to.
    expect(find.widgetWithText(TextButton, 'Back'), findsNothing);
    final field = find.byType(TextField);
    final sendButton = find.widgetWithText(FilledButton, 'Send to Native');
    await tester.enterText(field, editedText);
    await tester.tap(sendButton);
    await tester.pumpAndSettle();
    expect(dismissCalls, 0);
    expect(tester.widget<TextField>(field).controller?.text, editedText);
    expect(tester.widget<FilledButton>(sendButton).onPressed, isNotNull);

    // Explicitly mock the null response produced by a missing native handler.
    messenger.setMockMethodCallHandler(_testChannel, (MethodCall call) async {
      throw MissingPluginException();
    });
    await tester.tap(sendButton);
    await tester.pumpAndSettle();
    expect(dismissCalls, 0);
    expect(tester.widget<TextField>(field).controller?.text, editedText);
    expect(tester.widget<FilledButton>(sendButton).onPressed, isNotNull);
  });
}
