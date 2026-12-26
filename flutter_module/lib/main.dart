// Flutter's official Material package supplies the app shell and standard widgets.
import 'package:material_ui/material_ui.dart';

// A Flutter engine invokes this Dart entry point when it starts the module.
// runApp attaches the root widget to the engine's Flutter view.
void main() {
  runApp(const FlutterModuleApp());
}

// The app shell has no mutable state. StatelessWidget lets Flutter rebuild it
// when its configuration or inherited values change.
class FlutterModuleApp extends StatelessWidget {
  // A const constructor lets Dart reuse this configuration. The optional key
  // is forwarded to the base class so Flutter can identify this widget if needed.
  const FlutterModuleApp({super.key});

  // Flutter calls build to describe the UI. The context identifies this widget's
  // position in the tree. This shell needs no values from ancestors yet.
  @override
  Widget build(BuildContext context) {
    // MaterialApp supplies default styling and the home route for standalone use.
    // Hiding the debug banner keeps the startup screen to a single text widget.
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        // The temporary text confirms the generated platform runner has rendered Dart.
        body: SafeArea(child: Center(child: Text('Flutter module'))),
      ),
    );
  }
}
