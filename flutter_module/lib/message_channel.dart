// The foundation library supplies debugPrint for reporting channel errors.
import 'package:flutter/foundation.dart';
// Flutter services supply MethodChannel and the platform exception types.
import 'package:flutter/services.dart';

// The Android and iOS hosts use this exact name on their engine's messenger.
const _messageChannel = MethodChannel('com.example.addtoappdemo/messages');

// Dart announces readiness, the native host sends a String, and Dart can return an edit.
const _flutterReady = 'flutterReady';
const _setInitialMessage = 'setInitialMessage';
const _returnMessage = 'returnMessage';
// Back ends the current native presentation without submitting the field's text.
const _cancelVisit = 'cancelVisit';

// Read the initial text before building the first Flutter frame. The caller must
// initialize Flutter's bindings so the default binary messenger is available.
// The named record carries the text and whether the form has a native Back target.
Future<({String message, bool hosted})> loadInitialMessage() async {
  // Null means a message has yet to arrive. An empty string is a valid input.
  String? initialMessage;

  // Install the Dart handler before announcing readiness. The handler returns
  // a Future that completes with the acknowledgement sent back to native code.
  _messageChannel.setMethodCallHandler((MethodCall call) async {
    if (call.method != _setInitialMessage) {
      // The channel reports this method as unsupported to the native caller.
      throw MissingPluginException('Unknown message method: ${call.method}');
    }

    // The standard codec decodes the argument as an Object. Validate its type
    // before giving it to the text controller. Empty strings pass this check.
    final Object? argument = call.arguments;
    if (argument is! String) {
      throw PlatformException(
        code: 'invalid_initial_message',
        message: 'The initial message must be a String.',
      );
    }

    // Store the text before acknowledging it. The host can now finish flutterReady.
    initialMessage = argument;
    return true;
  });

  try {
    // This Future completes after native code receives the acknowledgement.
    // Awaiting it leaves the Dart event loop free to handle the incoming call.
    await _messageChannel.invokeMethod<void>(_flutterReady);
    return (message: initialMessage ?? '', hosted: true);
  } on MissingPluginException {
    // The generated standalone runner has no demo host handler. Open an empty form.
    return (message: '', hosted: false);
  } on PlatformException catch (error) {
    // Report the error code without including the user's text, then open an editable form.
    debugPrint('Could not load the initial message (${error.code}).');
    // A host replied with an error. Leave Back available even without initial text.
    return (message: '', hosted: true);
  } finally {
    // The initial message is needed once per launch. Remove the Dart callback
    // so it does not outlive this startup operation.
    _messageChannel.setMethodCallHandler(null);
  }
}

// The Future completes when the host accepts the text and replies with null.
// Platform and missing-handler exceptions propagate to the screen for handling.
Future<void> returnMessageToNative(String message) =>
    _messageChannel.invokeMethod<void>(_returnMessage, message);

// No argument is sent because a canceled visit must never change the native text.
Future<void> cancelNativeVisit() =>
    _messageChannel.invokeMethod<void>(_cancelVisit);
