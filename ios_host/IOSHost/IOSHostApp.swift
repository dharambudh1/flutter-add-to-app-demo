// SwiftUI provides the app lifecycle, scene, and view types for the native host.
import SwiftUI

// @main makes this type the app entry point. SwiftUI starts the app and
// connects its scenes to the system lifecycle, so no custom delegate is needed here.
@main
struct IOSHostApp: App {
    // SwiftUI reads body to discover the app's scenes. "some Scene" lets this
    // property expose the Scene interface while Swift infers its concrete type.
    var body: some Scene {
        // WindowGroup gives iOS the root view to show when a window opens.
        WindowGroup {
            ContentView()
        }
    }
}
