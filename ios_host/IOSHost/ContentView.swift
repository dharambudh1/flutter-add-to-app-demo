// SwiftUI provides the View protocol and its standard text and layout APIs.
import SwiftUI

// This root view is the Phase 1 smoke test for native rendering.
struct ContentView: View {
    // SwiftUI reads body to build the visible view. "some View" keeps the
    // composed type inferred, including the type created by the frame modifier.
    var body: some View {
        // Expand the frame within the system safe area so the default center
        // alignment places the text in the middle of the window.
        Text("iOS host")
            .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
