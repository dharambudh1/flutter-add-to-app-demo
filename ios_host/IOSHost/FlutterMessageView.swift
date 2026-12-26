// Flutter exposes the UIKit view controller that renders the shared Dart module.
import Flutter
// SwiftUI's representable protocol adapts a UIKit controller to the sheet.
import SwiftUI

// SwiftUI creates one controller for each presentation and removes it on dismissal.
struct FlutterMessageView: UIViewControllerRepresentable {
    // Context carries SwiftUI's environment and coordinator for the wrapper.
    // Passing nil uses the packaged Dart project and creates the view in code.
    // FlutterViewController starts and owns the engine for this presentation.
    func makeUIViewController(context: Context) -> FlutterViewController {
        FlutterViewController(project: nil, nibName: nil, bundle: nil)
    }

    // SwiftUI calls this on redraws. The existing controller owns its rendering
    // and editing state until the sheet is removed.
    func updateUIViewController(_ uiViewController: FlutterViewController, context: Context) {}
}
