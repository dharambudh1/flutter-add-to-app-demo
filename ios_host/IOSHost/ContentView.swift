// SwiftUI provides the native form, its bindings, and the sheet presentation API.
import SwiftUI

// The native screen owns the text and controls when Flutter is presented.
struct ContentView: View {
    // @State keeps these values across SwiftUI redraws and refreshes views that read them.
    @State private var message = ""
    @State private var showsFlutter = false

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

                // The closure runs on tap and tells SwiftUI to present the sheet.
                Button("Send to Flutter") {
                    showsFlutter = true
                }
                .buttonStyle(.borderedProminent)
            }
            .padding(24)
        }
        // SwiftUI owns the presentation and sets the binding back to false after
        // a swipe down. The native text stays in this view during the visit.
        .sheet(isPresented: $showsFlutter) {
            FlutterMessageView()
        }
    }
}
