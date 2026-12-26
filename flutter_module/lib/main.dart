// Flutter services provide SystemNavigator, which can close the native Flutter screen.
import 'package:flutter/services.dart';
// Flutter's official Material package supplies the app shell and standard widgets.
import 'package:material_ui/material_ui.dart';

// A Flutter engine invokes this Dart entry point when it starts the module.
// runApp attaches the root widget to the engine's Flutter view.
void main() {
  runApp(const FlutterModuleApp());
}

// The app shell has no mutable state. StatelessWidget describes its configuration.
class FlutterModuleApp extends StatelessWidget {
  // The optional key is forwarded to the base class so Flutter can identify this widget.
  const FlutterModuleApp({super.key});

  // Flutter calls build to describe the UI. The context identifies this point in the tree.
  @override
  Widget build(BuildContext context) {
    // MaterialApp supplies default Material styling and the initial Flutter route.
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: MessageScreen(),
    );
  }
}

// A StatefulWidget lets the editable form own a controller for as long as the screen lives.
class MessageScreen extends StatefulWidget {
  // The constructor supplies the widget configuration; the State holds the mutable data.
  const MessageScreen({super.key});

  // Flutter calls createState when it inserts this screen into the tree.
  @override
  State<MessageScreen> createState() => _MessageScreenState();
}

// The leading underscore keeps this implementation private to its Dart library.
class _MessageScreenState extends State<MessageScreen> {
  // Create one controller per screen. It stores the text and selection across rebuilds.
  final TextEditingController _messageController = TextEditingController();

  // Flutter calls build again if inherited values such as window size change.
  @override
  Widget build(BuildContext context) {
    // Scaffold adjusts the available body space when the keyboard appears. SafeArea
    // avoids system overlays, and ListView keeps the button reachable when space is tight.
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            // The instructions, field, and button are the only visible controls.
            const Text('Enter or modify the message to send back to Native.'),
            const SizedBox(height: 16),
            // Semantics names the input for assistive technology without a visible label.
            Semantics(
              label: 'Message',
              child: TextField(
                controller: _messageController,
                decoration: const InputDecoration(border: OutlineInputBorder()),
              ),
            ),
            const SizedBox(height: 16),
            // Align keeps the button at its natural width. In this navigation milestone,
            // the tap requests that Android close FlutterActivity and show its caller.
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: FilledButton(
                onPressed: SystemNavigator.pop,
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
