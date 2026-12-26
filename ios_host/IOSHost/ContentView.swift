// SwiftUI provides the native form, its bindings, and the sheet presentation API.
import SwiftUI

// The native screen owns the text and controls when Flutter is presented.
struct ContentView: View {
    // @State keeps the native text and the active Flutter visit across redraws.
    @State private var message = ""
    @State private var flutterVisit: FlutterVisit?

    // An identifiable item lets SwiftUI keep one sheet per visit. Its immutable
    // message is the value captured when the button was tapped.
    private struct FlutterVisit: Identifiable {
        let id = UUID()
        let initialMessage: String
    }

    // SwiftUI calls body to describe the visible UI. The some View return type
    // lets Swift infer the concrete view built by the layout and modifiers.
    var body: some View {
        // Scrolling keeps the button reachable when the keyboard reduces the space.
        ScrollView {
            // The form shows one instruction, one editable field, and one action.
            VStack(alignment: .leading, spacing: 16) {
                Text("Enter a message to send to Flutter.")

                // The dollar prefix creates a two-way binding to the native state.
                TextField("Message", text: $message)
                    .textFieldStyle(.roundedBorder)

                // Capture the current message before SwiftUI builds the sheet.
                Button("Send to Flutter") {
                    flutterVisit = FlutterVisit(initialMessage: message)
                }
                .buttonStyle(.borderedProminent)
            }
            .padding(24)
        }
        // A non-nil item presents the sheet. SwiftUI clears it on dismissal
        // while the native text remains in the separate message state.
        .sheet(item: $flutterVisit) { visit in
            FlutterMessageView(initialMessage: visit.initialMessage) { editedMessage in
                // Apply the result only to the visit that is still on screen.
                // A canceled or replaced sheet cannot overwrite the native field.
                guard flutterVisit?.id == visit.id else { return }
                message = editedMessage

                // Clearing the item lets SwiftUI dismiss the sheet it presented.
                flutterVisit = nil
            }
        }
    }
}
