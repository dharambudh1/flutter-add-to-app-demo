// SwiftUI provides the native form, field focus, and full-screen presentation.
import SwiftUI

// The native screen owns the text and controls when Flutter is presented.
struct ContentView: View {
    // @State keeps the form text and active Flutter visit across redraws.
    @State private var message = ""
    @State private var flutterVisit: FlutterVisit?

    // @FocusState tracks whether the field is editing. Setting it to false
    // dismisses the software keyboard without changing the text.
    @FocusState private var messageFocused: Bool

    // An identifiable item gives each presentation a unique ID and an immutable
    // snapshot of the message captured when the button was tapped.
    private struct FlutterVisit: Identifiable {
        let id = UUID()
        let initialMessage: String
    }

    // SwiftUI calls body to describe the visible UI. The some View return type
    // lets Swift infer the concrete view built by the layout and modifiers.
    var body: some View {
        // Use the visible scroll area as the minimum height so the blank space
        // below the controls is an outside tap target as well.
        GeometryReader { viewport in
            ScrollView {
                // The form shows one instruction, one editable field, and one action.
                VStack(alignment: .leading, spacing: 16) {
                    Text("Enter a message to send to Flutter.")

                    // Two-way bindings connect the field to its text and focus state.
                    TextField("Message", text: $message)
                        .textFieldStyle(.roundedBorder)
                        .focused($messageFocused)

                    // Dismiss the keyboard and capture the message before opening Flutter.
                    Button("Send to Flutter") {
                        messageFocused = false
                        flutterVisit = FlutterVisit(initialMessage: message)
                    }
                    .buttonStyle(.borderedProminent)
                }
                .padding(24)
                .frame(maxWidth: .infinity, minHeight: viewport.size.height, alignment: .topLeading)
                // Handle taps behind the controls so the field and button keep
                // their own gestures. A content shape makes the clear area tappable.
                .background {
                    Color.clear
                        .contentShape(Rectangle())
                        .onTapGesture { messageFocused = false }
                }
            }
        }
        // A non-nil item presents Flutter as a full-screen destination.
        .fullScreenCover(item: $flutterVisit) { visit in
            FlutterMessageView(initialMessage: visit.initialMessage) { editedMessage in
                // Ignore callbacks from a visit that has already closed.
                guard flutterVisit?.id == visit.id else { return }

                // Back returns nil. An accepted empty string still clears the field.
                if let editedMessage {
                    message = editedMessage
                }

                // Clearing the item lets SwiftUI dismiss its full-screen presentation.
                flutterVisit = nil
            }
            // Flutter handles its own system insets and draws the screen background.
            .ignoresSafeArea()
        }
    }
}
