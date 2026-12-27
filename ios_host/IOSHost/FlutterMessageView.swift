// Flutter supplies the UIKit controller and channel APIs. Its Objective-C
// sentinel is exposed as a global variable, so import the module as preconcurrency.
@preconcurrency import Flutter
// SwiftUI's representable protocol adapts a UIKit controller to the full-screen view.
import SwiftUI

// SwiftUI creates one controller for each presentation and removes it on dismissal.
struct FlutterMessageView: UIViewControllerRepresentable {
    // Read the launch snapshot supplied by the SwiftUI form.
    let initialMessage: String

    // SwiftUI receives a string on submission or nil when Back cancels the visit.
    let onClose: @MainActor (String?) -> Void

    // SwiftUI creates the coordinator once per presentation. It keeps the channel
    // alive through updates of the SwiftUI value that describes this controller.
    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    // Passing nil uses the packaged Dart project and creates the controller in code.
    // The constructor prepares an on-demand engine. It starts Dart when its view loads.
    func makeUIViewController(context: Context) -> FlutterViewController {
        let controller = FlutterViewController(project: nil, nibName: nil, bundle: nil)
        // Register through the controller's engine messenger before SwiftUI loads the view.
        context.coordinator.attach(
            to: controller.binaryMessenger,
            initialMessage: initialMessage,
            onClose: onClose
        )
        return controller
    }

    // SwiftUI calls this on redraws. The existing controller owns its rendering
    // and editing state until the full-screen presentation is removed.
    func updateUIViewController(_ uiViewController: FlutterViewController, context: Context) {}

    // SwiftUI calls this when removing the presentation. Unregister while the engine
    // messenger is still available, then let the controller release its engine.
    static func dismantleUIViewController(_ uiViewController: FlutterViewController, coordinator: Coordinator) {
        coordinator.detach()
    }

    // UIKit creation, channel registration, and cleanup all run on the main actor.
    @MainActor
    final class Coordinator {
        // Keep the same wire names as Android and the shared Dart module.
        private static let channelName = "com.example.addtoappdemo/messages"
        private static let flutterReady = "flutterReady"
        private static let setInitialMessage = "setInitialMessage"
        private static let returnMessage = "returnMessage"
        private static let cancelVisit = "cancelVisit"

        // A nil channel means no Flutter visit is attached to this coordinator.
        private var channel: FlutterMethodChannel?

        // The binary messenger sends bytes between Swift and this engine's Dart isolate.
        func attach(
            to messenger: FlutterBinaryMessenger,
            initialMessage: String,
            onClose: @escaping @MainActor (String?) -> Void
        ) {
            let channel = FlutterMethodChannel(name: Self.channelName, binaryMessenger: messenger)
            self.channel = channel

            // A weak capture keeps the registered callback from owning the channel.
            channel.setMethodCallHandler { [weak self] call, result in
                guard let self, let channel = self.channel else {
                    result(FlutterError(code: "host_closed", message: "The Flutter screen is closing.", details: nil))
                    return
                }

                switch call.method {
                case Self.flutterReady:
                    // Dart announces readiness after it installs the receiving handler.
                    self.sendInitialMessage(initialMessage, on: channel, readyResult: result)
                case Self.returnMessage:
                    // Accept a String, including empty text, before handing it to SwiftUI.
                    guard let editedMessage = call.arguments as? String else {
                        result(FlutterError(
                            code: "invalid_edited_message",
                            message: "The edited message must be a String.",
                            details: nil
                        ))
                        return
                    }

                    // Acknowledge the accepted edit before SwiftUI dismisses the screen.
                    result(nil)
                    onClose(editedMessage)
                case Self.cancelVisit:
                    // Acknowledge Back and close without passing a value to the form.
                    result(nil)
                    onClose(nil)
                default:
                    result(FlutterMethodNotImplemented)
                }
            }
        }

        // Send the launch snapshot and complete flutterReady after the Dart reply.
        private func sendInitialMessage(
            _ initialMessage: String,
            on channel: FlutterMethodChannel,
            readyResult: @escaping FlutterResult
        ) {
            channel.invokeMethod(Self.setInitialMessage, arguments: initialMessage) { reply in
                if let error = reply as? FlutterError {
                    // Forward a Dart error to the code awaiting the readiness call.
                    readyResult(error)
                } else if (reply as AnyObject?) === FlutterMethodNotImplemented {
                    readyResult(FlutterError(
                        code: "initial_message_unavailable",
                        message: "Flutter did not register setInitialMessage.",
                        details: nil
                    ))
                } else if let acknowledged = reply as? Bool, acknowledged {
                    // A nil response is the channel's success acknowledgement for flutterReady.
                    readyResult(nil)
                } else {
                    readyResult(FlutterError(
                        code: "initial_message_unacknowledged",
                        message: "Flutter did not acknowledge the initial message.",
                        details: nil
                    ))
                }
            }
        }

        // Passing nil releases the messenger's handler. Drop the channel reference too.
        func detach() {
            channel?.setMethodCallHandler(nil)
            channel = nil
        }
    }
}
