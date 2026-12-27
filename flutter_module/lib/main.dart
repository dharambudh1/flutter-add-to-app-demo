// Flutter foundation identifies the platform that owns dismissal after a return.
import 'package:flutter/foundation.dart' show defaultTargetPlatform;
// Flutter services provide the host navigation request and channel exceptions.
import 'package:flutter/services.dart';
// The Material package supplies widgets and re-exports debugPrint for error reporting.
import 'package:material_ui/material_ui.dart';

// The shared channel loads the launch text and returns the user's edit.
import 'message_channel.dart';

// A Flutter engine invokes this Dart entry point when it starts the module.
// Initialize the binary messenger, await the initial text, then attach the root
// widget so the text is in the field when the first frame is built.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final launch = await loadInitialMessage();
  runApp(
    FlutterModuleApp(initialMessage: launch.message, hosted: launch.hosted),
  );
}

// The app shell has no mutable state. StatelessWidget describes its configuration.
class FlutterModuleApp extends StatelessWidget {
  // The optional key is forwarded to the base class so Flutter can identify this widget.
  const FlutterModuleApp({
    super.key,
    required this.initialMessage,
    required this.hosted,
  });

  // The launch snapshot is read-only. Changes made later belong to the text controller.
  final String initialMessage;
  // Standalone runners have no native screen to go back to.
  final bool hosted;

  // Flutter calls build to describe the UI. The context identifies this point in the tree.
  @override
  Widget build(BuildContext context) {
    // MaterialApp supplies default Material styling and the initial Flutter route.
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: MessageScreen(initialMessage: initialMessage, hosted: hosted),
    );
  }
}

// A StatefulWidget lets the editable form own a controller for as long as the screen lives.
class MessageScreen extends StatefulWidget {
  // The constructor supplies the widget configuration; the State holds the mutable data.
  const MessageScreen({
    super.key,
    required this.initialMessage,
    required this.hosted,
  });

  // Seed the field with the launch snapshot from the app entry point.
  final String initialMessage;
  // Only a native visit gets the toolbar Back button.
  final bool hosted;

  // Flutter calls createState when it inserts this screen into the tree.
  @override
  State<MessageScreen> createState() => _MessageScreenState();
}

// The leading underscore keeps this implementation private to its Dart library.
class _MessageScreenState extends State<MessageScreen> {
  // The controller stores the text and selection across rebuilds.
  // late final lets initState initialize it once using the widget's input.
  late final TextEditingController _messageController;

  // Keep Back and Send from racing while the host processes either request.
  bool _leaving = false;

  // Flutter calls initState once, before the screen builds. Seed the existing
  // field here so a later rebuild never overwrites the user's edits.
  @override
  void initState() {
    super.initState();
    _messageController = TextEditingController(text: widget.initialMessage);
  }

  // Both actions share the same pending state and recover together on errors.
  Future<void> _completeVisit({required bool submit}) async {
    // This check also covers a second tap before Flutter redraws the disabled button.
    if (_leaving) return;
    setState(() => _leaving = true);

    try {
      if (!submit) {
        await cancelNativeVisit();
        return;
      }
      // Snapshot the controller now. The channel carries a String, including empty text.
      await returnMessageToNative(_messageController.text);
      // Android needs a request to finish its activity after accepting the result.
      // On iOS the SwiftUI host clears its active visit when it accepts the edit.
      // The mounted check accounts for Back removing the widget during the call.
      if (mounted && defaultTargetPlatform == TargetPlatform.android) {
        await SystemNavigator.pop();
      }
    } on MissingPluginException {
      // A standalone runner has no receiving screen. Keep the current edit available.
    } on PlatformException catch (error) {
      // Keep the form open for retry. Report the code without logging the user's text.
      debugPrint('Could not complete the Flutter visit (${error.code}).');
    } finally {
      // Calling setState after disposal is invalid if the activity has already finished.
      if (mounted) setState(() => _leaving = false);
    }
  }

  // Flutter calls build again if inherited values such as window size change.
  @override
  Widget build(BuildContext context) {
    // Scaffold adjusts the available body space when the keyboard appears. SafeArea
    // avoids system overlays, and ListView keeps the button reachable when space is tight.
    return Scaffold(
      // The Flutter form is the first route in a host-owned screen. Its Back
      // button calls the host because Flutter has no previous route to pop.
      appBar: widget.hosted
          ? AppBar(
              leadingWidth: 80,
              // Use a visible localized label without requiring an icon font.
              leading: TextButton(
                onPressed: _leaving
                    ? null
                    : () => _completeVisit(submit: false),
                child: Text(
                  MaterialLocalizations.of(context).backButtonTooltip,
                ),
              ),
              automaticallyImplyLeading: false,
            )
          : null,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            // The body keeps one instruction, one field, and one submit button.
            const Text('Enter or modify the message to send back to Native.'),
            const SizedBox(height: 16),
            // Semantics names the input for assistive technology without a visible label.
            Semantics(
              label: 'Message',
              child: TextField(
                controller: _messageController,
                // Touching the field uses its usual focus handling. On mobile
                // an explicit outside callback is needed to dismiss on a touch.
                onTapOutside: (_) =>
                    FocusManager.instance.primaryFocus?.unfocus(),
                decoration: const InputDecoration(border: OutlineInputBorder()),
              ),
            ),
            const SizedBox(height: 16),
            // Align keeps the button at its natural width. A null callback
            // disables the button while the asynchronous return is in flight.
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: FilledButton(
                onPressed: _leaving ? null : () => _completeVisit(submit: true),
                child: const Text('Send to Native'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Flutter calls dispose when it removes the State permanently. Release the
  // controller's listeners before letting the base State finish its cleanup.
  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }
}
