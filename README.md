# Flutter Add-to-App Demo

A hands-on demo of embedding one Flutter module in two native applications. The Android host uses Kotlin and Jetpack Compose, and the iOS host uses Swift and SwiftUI. Each host passes text to Flutter, where the user can edit it and return the result to the same native text field.

Flutter Add-to-App lets an existing application keep its native entry point and adopt Flutter for selected screens. A team can use it to share a new onboarding flow or settings screen across platforms while keeping its existing application and navigation. This project starts with empty native hosts so the integration is easy to see and reproduce. [Flutter Add-to-App overview](https://docs.flutter.dev/add-to-app)

## Contents

- [Features](#features)
- [Project status](#project-status)
- [App flow](#app-flow)
- [Demo screenshots](#demo-screenshots)
- [Project structure](#project-structure)
- [Architecture and engine lifecycle](#architecture-and-engine-lifecycle)
- [Verified toolchain](#verified-toolchain)
- [Run the standalone projects](#run-the-standalone-projects)
- [Shared channel contract](#shared-channel-contract)
- [Android message exchange](#android-message-exchange)
- [iOS message exchange](#ios-message-exchange)
- [Technical concepts](#technical-concepts)
- [Verification](#verification)
- [Troubleshooting](#troubleshooting)
- [Interview preparation](#interview-preparation)
- [References](#references)
- [Author and license](#author-and-license)

## Features

- One shared Flutter screen, opened full screen from a native Compose form on Android or a SwiftUI form on iOS.
- Bidirectional text exchange over one channel contract, with empty strings and Unicode supported.
- A Back button that cancels the visit and preserves the last accepted native value.
- Tap a text field to open the keyboard. Tap outside the field to dismiss it.
- An independently runnable Flutter module for editing and testing the shared UI.

## Project status

| Milestone | Status |
| --- | --- |
| Fresh Android host, iOS host, and Flutter module | Built and launched independently |
| Android source integration with `FlutterActivity` | Build, launch, and navigation verified on the API 37 emulator |
| Android bidirectional `MethodChannel` | Round trip verified on the API 37 emulator |
| iOS integration with `FlutterViewController` | Swift package embedding, Flutter presentation, and dismissal verified on the iOS 27.3 simulator |
| iOS bidirectional `FlutterMethodChannel` | Round trip verified on the iOS 27.3 simulator |
| Final cross-platform verification | Both debug hosts and standalone runners checked. Remaining limits are listed below. |
| Demo screenshots | Captured both screens on each platform |

## App flow

The same flow runs on Android and iOS. Each visit starts with the current native text. After returning, you can open Flutter again with the latest value.

```mermaid
flowchart TD
    Launch(["Launch the app"]) --> Native["Native screen<br/>Enter or edit a message"]
    Native -->|"Send to Flutter"| Flutter["Full-screen Flutter form<br/>The native message is already in the text field"]
    Flutter --> Edit["Edit the message"]
    Edit --> Choice{"Choose an action"}
    Choice -->|"Send to Native"| Save["Close Flutter and update the native field"]
    Choice -->|"Back"| Cancel["Close Flutter and keep the original native text"]
    Save --> Native
    Cancel --> Native
```

## Demo screenshots

The native screen is on the left and shows the value after **Send to Native**. The Flutter screen is on the right and shows **Hello from Native** when it first opens. Select an image to open the full-resolution capture.

| Platform | Native screen after the return | Flutter screen on open |
| --- | --- | --- |
| Android | <a href="docs/screenshots/android-native.png"><img src="docs/screenshots/android-native.png" width="270" alt="Jetpack Compose displaying the returned text Hello from Flutter"></a> | <a href="docs/screenshots/android-flutter.png"><img src="docs/screenshots/android-flutter.png" width="270" alt="Flutter on Android with Hello from Native in the text field"></a> |
| iOS | <a href="docs/screenshots/ios-native.png"><img src="docs/screenshots/ios-native.png" width="270" alt="SwiftUI displaying the returned text Hello from Native edited"></a> | <a href="docs/screenshots/ios-flutter.png"><img src="docs/screenshots/ios-flutter.png" width="270" alt="Full-screen Flutter on iOS with Hello from Native in the text field"></a> |

## Project structure

```text
add_to_app_demo/
├── android_host/
│   ├── .gitignore
│   ├── settings.gradle.kts
│   ├── gradle.properties
│   ├── gradle/wrapper/
│   │   ├── gradle-wrapper.jar
│   │   └── gradle-wrapper.properties
│   ├── gradlew
│   ├── gradlew.bat
│   └── app/
│       ├── build.gradle.kts
│       └── src/main/
│           ├── AndroidManifest.xml
│           ├── kotlin/com/example/addtoappdemo/android/
│           │   ├── MainActivity.kt
│           │   └── FlutterMessageActivity.kt
│           └── res/values/strings.xml
├── ios_host/
│   ├── .gitignore
│   ├── Config.xcconfig
│   ├── IOSHost.xcodeproj/
│   │   ├── project.pbxproj
│   │   └── xcshareddata/xcschemes/IOSHost.xcscheme
│   └── IOSHost/
│       ├── IOSHostApp.swift
│       ├── ContentView.swift
│       └── FlutterMessageView.swift
├── flutter_module/
│   ├── .gitignore
│   ├── .metadata
│   ├── README.md
│   ├── analysis_options.yaml
│   ├── pubspec.yaml
│   ├── pubspec.lock
│   ├── lib/
│   │   ├── main.dart
│   │   └── message_channel.dart
│   └── test/widget_test.dart
├── docs/
│   └── screenshots/
│       ├── android-flutter.png
│       ├── android-native.png
│       ├── ios-flutter.png
│       └── ios-native.png
├── .gitignore
└── README.md
```

- **Android host.** [Gradle settings](android_host/settings.gradle.kts) pin AGP, select repositories, and register `:app` and the generated `:flutter` library. The [app build script](android_host/app/build.gradle.kts) declares Kotlin, Compose, SDK settings, and the Flutter project dependency. [Gradle properties](android_host/gradle.properties) configure AndroidX and the build JVM. The [manifest](android_host/app/src/main/AndroidManifest.xml) declares the launcher and Flutter activities and references [string resources](android_host/app/src/main/res/values/strings.xml). [MainActivity](android_host/app/src/main/kotlin/com/example/addtoappdemo/android/MainActivity.kt) attaches the Compose form. [FlutterMessageActivity](android_host/app/src/main/kotlin/com/example/addtoappdemo/android/FlutterMessageActivity.kt) owns the Flutter screen and its Android channel handler. The Gradle wrapper pins the Gradle version independently of any system installation.
- **iOS host.** The [Xcode project](ios_host/IOSHost.xcodeproj/project.pbxproj) defines the application target, source membership, build phases, and local `FlutterNativeIntegration` package reference. The [shared scheme](ios_host/IOSHost.xcodeproj/xcshareddata/xcschemes/IOSHost.xcscheme) prepares the package and defines which target Xcode builds and launches. [Config.xcconfig](ios_host/Config.xcconfig) holds the package location, framework search path, deployment target, language mode, bundle identifier, and generated Info.plist settings. [IOSHostApp](ios_host/IOSHost/IOSHostApp.swift) declares the SwiftUI entry point and window scene. [ContentView](ios_host/IOSHost/ContentView.swift) owns the native form and active presentation. [FlutterMessageView](ios_host/IOSHost/FlutterMessageView.swift) adapts `FlutterViewController` to SwiftUI and owns the iOS channel handler for each visit.
- **Flutter module.** [pubspec.yaml](flutter_module/pubspec.yaml) specifies the Dart SDK, dependencies, and module identifiers. [pubspec.lock](flutter_module/pubspec.lock) records the exact resolution. [lib/main.dart](flutter_module/lib/main.dart) initializes Flutter and starts the Dart widget tree with the text received by [message_channel.dart](flutter_module/lib/message_channel.dart). [analysis_options.yaml](flutter_module/analysis_options.yaml) configures linting. The [widget test](flutter_module/test/widget_test.dart) verifies the field is prefilled and editable.
- **Generated files.** Flutter maintains `.metadata` and regenerates the module's hidden `.android/` and `.ios/` platform runners. Those runners make `flutter run` possible independently of the native hosts. Keep edits in the maintained Dart sources or native host projects. The [root ignore rules](.gitignore) and the project-level rules exclude generated runners, local build outputs, caches, and signing material. The module metadata, dependency lockfile, Gradle wrapper, Xcode project, and shared scheme belong in the repository.
- **Screenshots.** `docs/screenshots/` contains the four emulator and simulator captures shown above.

## Architecture and engine lifecycle

The native form owns the last accepted text and handles navigation. Compose saves that value with `rememberSaveable`, and SwiftUI keeps it in `@State`. Each launch captures a string snapshot. The Flutter form owns the in-progress edit in a `TextEditingController` and disposes it when its widget state is removed. That split keeps cancellation simple because the native form changes only after a valid submission.

```mermaid
flowchart LR
    subgraph Android["android_host"]
        Compose["Compose form"] <-->|"Intent and activity result"| Activity["FlutterMessageActivity"]
        Activity --- AndroidEngine["Android FlutterEngine"]
    end
    subgraph Shared["flutter_module"]
        Channel["Dart channel and startup handshake"] --- Form["Flutter form and text controller"]
    end
    subgraph IOS["ios_host"]
        SwiftUI["SwiftUI form"] <-->|"Active visit and completion closure"| Controller["FlutterViewController and coordinator"]
        Controller --- IOSEngine["iOS FlutterEngine"]
    end
    AndroidEngine <-->|"BinaryMessenger"| Channel
    IOSEngine <-->|"BinaryMessenger"| Channel
```

The diagram shows shared Dart source. Each application packages its own copy, and each Flutter visit runs in its own Dart isolate with its own channel handlers. An isolate is a Dart execution context with its own memory. A `FlutterEngine` runs Dart, coordinates rendering, and provides the engine's connection for platform messages. On Android, its `DartExecutor` starts the bundled Dart entry point and exposes the engine's `BinaryMessenger`. On iOS, the coordinator gets the messenger from the controller's engine. `FlutterActivity` and `FlutterViewController` connect Flutter's rendering and input to their native screen lifecycles. [Flutter load sequence and engine lifecycle](https://docs.flutter.dev/add-to-app/performance) · [Android DartExecutor API](https://api.flutter.dev/javadoc/io/flutter/embedding/engine/dart/DartExecutor.html)

```mermaid
stateDiagram-v2
    [*] --> NativeForm
    NativeForm --> EngineCreated: Open Flutter
    EngineCreated --> Handshake: Host handler installed and Dart starts
    Handshake --> FlutterForm: Initial text received or blank fallback
    FlutterForm --> FlutterForm: Edit text or retry after channel failure
    FlutterForm --> Teardown: Accept edit or cancel
    Teardown --> NativeForm: Remove host handler and release visit engine
```

The Android activity owns its new engine and unregisters the handler in `cleanUpFlutterEngine`. On iOS, SwiftUI dismantles its UIKit wrapper and the coordinator unregisters its handler. The controller's implicit engine uses the default non-headless lifecycle, so its Dart execution ends when the controller detaches. Dart removes its startup handler after the handshake. Each visit starts with fresh Dart state even if Flutter's process-wide runtime is already initialized.

Creating an engine on demand gives each visit a clear owner and cleanup point. It also puts engine startup on the path to the first Flutter frame. A retained engine can move that cost earlier at the expense of keeping Dart state and memory alive. The native forms and the shared widget each hold a single string, so local state and a small channel wrapper cover the demo's needs. There are no persistent storage or network dependencies. [Flutter performance and memory](https://docs.flutter.dev/add-to-app/performance)

## Verified toolchain

| Component | Verified version or setting |
| --- | --- |
| Development machine | Apple silicon macOS 27.3.1 |
| Flutter and Dart | Flutter 3.50.0 stable, Dart 3.14.0 |
| Android native build | Java 17.0.14, Gradle wrapper 9.9.4, AGP 9.5.3 |
| Android UI | Kotlin and Compose compiler plugin 2.5.0, Compose BOM 2026.09.00, Activity Compose 1.13.1 |
| Android SDK levels | Compile and target API 37.0, minimum API 24 |
| iOS native build | Xcode 27.3 (27C47), iOS 27.3 SDK, Swift 6.4.4 compiler in Swift 6 language mode |
| iOS deployment target | iOS 15.0 |
| Flutter dependencies | Official Material UI 1.14.0 and Flutter Lints 6.0.0 |

Android uses Compose BOM 2026.09.00 because its Compose UI artifacts support the installed API 37.0 SDK. The later 2026.11.01 and 2026.12.00 BOMs resolve Compose UI artifacts that require API 37.1. Flutter's standalone Android runner carries its own build settings. The native Android host uses the versions in this table to build and package Flutter from source. [AGP 9.5 release notes](https://developer.android.com/build/releases/agp-9-5-0-release-notes) · [Compose BOM guidance](https://developer.android.com/develop/ui/compose/bom) · [Flutter deployment platforms](https://docs.flutter.dev/reference/supported-platforms)

## Run the standalone projects

Start each command block from the repository root. Install Flutter 3.50.0, JDK 17, and the Android 17 SDK with platform tools and an emulator image. For the iOS build, use macOS with Xcode 27.3 selected and an iOS 27.3 simulator installed. Boot the simulator or emulator before running the relevant commands.

```sh
git clone https://github.com/dharambudh1/flutter-add-to-app-demo.git
cd flutter-add-to-app-demo
flutter doctor -v
```

`flutter doctor -v` reports the SDK locations and checks the platform tools Flutter can see. Android Studio and the Xcode editor are optional for the terminal build steps. The Android SDK and Xcode build tools are required for their respective hosts.

> The emulator and simulator IDs in the examples are shell variables. Use the IDs on your machine from `adb devices -l`, `xcrun simctl list devices booted`, or `flutter devices`.

### Android host

```sh
export JAVA_HOME="$(/usr/libexec/java_home -v 17)"
export ANDROID_HOME="${ANDROID_HOME:-$HOME/Library/Android/sdk}"
(cd flutter_module && flutter pub get)
cd android_host
"$ANDROID_HOME/platform-tools/adb" devices -l
ANDROID_DEVICE_ID=emulator-5554
./gradlew :app:assembleDebug
"$ANDROID_HOME/platform-tools/adb" -s "$ANDROID_DEVICE_ID" install -r app/build/outputs/apk/debug/app-debug.apk
"$ANDROID_HOME/platform-tools/adb" -s "$ANDROID_DEVICE_ID" shell am start -W -n com.example.addtoappdemo.android/.MainActivity
```

The wrapper downloads the pinned Gradle distribution on first use. `:app:assembleDebug` produces a debug APK, and `adb` installs it and starts the Compose form. Setting `JAVA_HOME` and `ANDROID_HOME` explicitly is useful when multiple JDKs or SDKs are installed.

The first `flutter pub get` in a fresh checkout is required because it creates the ignored `.android/include_flutter.groovy` script and the module's local SDK settings. The host's settings apply that script to register `:flutter`, and the app depends on it with `implementation(project(":flutter"))`. Gradle invokes Flutter's build plugin to compile the Dart source and packages the generated assets along with the Flutter engine. The engine repository uses Flutter's default download host unless `FLUTTER_STORAGE_BASE_URL` is set. The APK includes engine binaries for `armeabi-v7a`, `arm64-v8a`, and `x86_64`. [Flutter Android source integration](https://docs.flutter.dev/add-to-app/android/project-setup)

Tap **Send to Flutter** to open the Flutter form with the current native text. The host uses `FlutterActivity.NewEngineIntentBuilder` to launch its registered `FlutterMessageActivity` subclass with a fresh engine and the current text in an Android intent extra. The manifest declares the screen for internal launches and lists configuration changes delegated to Flutter. The parent activity starts Dart and owns engine cleanup. **Send to Native** sends the edited text and requests dismissal after Android acknowledges it. The Flutter Back button cancels the visit directly. Android system Back can also cancel an unsubmitted edit once the keyboard is closed. Compose keeps the native text in `rememberSaveable`. [Flutter activity setup](https://docs.flutter.dev/add-to-app/android/add-flutter-screen) · [SystemNavigator.pop](https://api.flutter.dev/flutter/services/SystemNavigator/pop.html)

```mermaid
flowchart LR
    A["Native Compose form"] -->|"Send to Flutter"| B["FlutterActivity starts a new engine"]
    B --> C["Dart displays the Flutter form"]
    C -->|"Send to Native"| D["Return edited text"]
    C -->|"Back or Android system Back"| E["Cancel and keep native text"]
    D --> F["Finish activity and release its engine"]
    E --> F
    F --> A
```

### iOS host

```sh
(cd flutter_module && flutter pub get && \
  flutter build swift-package --platform ios --no-codesign --no-pub)
cd ios_host
xcrun simctl list devices booted
IOS_SIMULATOR_ID='your-booted-simulator-id'
xcodebuild -project IOSHost.xcodeproj -scheme IOSHost -configuration Debug \
  -destination "id=$IOS_SIMULATOR_ID" -derivedDataPath DerivedData CODE_SIGNING_ALLOWED=NO build
xcrun simctl install "$IOS_SIMULATOR_ID" DerivedData/Build/Products/Debug-iphonesimulator/IOSHost.app
xcrun simctl launch "$IOS_SIMULATOR_ID" com.example.addtoappdemo.ios
```

`xcodebuild` builds the shared Debug scheme for the selected simulator. The signing override applies to this simulator build. The app opens the native form. From Xcode, you can open `IOSHost.xcodeproj`, choose the shared `IOSHost` scheme and a simulator, then run the app.

The package generation command is required after cloning and whenever the Flutter source or dependencies change. It generates the Debug, Profile, and Release artifacts under the ignored `flutter_module/build/ios/SwiftPackages/` directory. The module enables Swift Package Manager in `pubspec.yaml` for this project. The Xcode scheme's pre-action prepares the package for the selected build mode, and the target's **Assemble Flutter** phase runs the generated integration script. Swift Package Manager links the package product and embeds `Flutter.framework` and `App.framework`. The former supplies the engine and the latter carries the compiled Dart assets. Simulator verification uses unsigned builds. Physical-device signing and provisioning are separate setup. [Flutter iOS Swift Package Manager integration](https://docs.flutter.dev/add-to-app/ios/project-setup)

Tap **Send to Flutter** to present the Flutter form. SwiftUI's `.fullScreenCover(item:)` covers the native form. It follows an optional `@State` value that holds an identifiable visit and its text snapshot. `UIViewControllerRepresentable` creates the UIKit `FlutterViewController` when the full-screen presentation opens. That controller implicitly creates an engine for the visit using the bundled Dart project. On return, SwiftUI updates the field and clears the active visit, which removes the controller. The engine uses Flutter's default of stopping once detached. The SwiftUI `WindowGroup` supplies the native scene lifecycle. [Flutter iOS screen presentation](https://docs.flutter.dev/add-to-app/ios/add-flutter-screen) · [SwiftUI UIKit interoperability](https://developer.apple.com/documentation/swiftui/uiviewcontrollerrepresentable)

```mermaid
flowchart LR
    A["Native SwiftUI form"] -->|"Send to Flutter"| B["SwiftUI presents a full-screen view"]
    B --> C["Create FlutterViewController and engine"]
    C --> D["Render the shared Flutter form"]
    D -->|"Send to Native"| R["Apply the returned text"]
    D -->|"Back"| E["SwiftUI dismisses the screen"]
    R --> E
    E --> A
```

### Flutter module

```sh
cd flutter_module
flutter pub get
flutter analyze --no-pub
flutter test --no-pub
flutter devices
ANDROID_DEVICE_ID=emulator-5554
IOS_SIMULATOR_ID='your-booted-simulator-id'
flutter run --no-pub --no-resident -d "$ANDROID_DEVICE_ID"
flutter run --no-pub --no-resident -d "$IOS_SIMULATOR_ID"
```

`flutter pub get` resolves packages against the lockfile and prepares the generated runners. The analyzer checks the maintained Dart files, and the widget test builds and inspects the editable form in a test environment. Each `flutter run` uses a generated standalone wrapper. Omit `--no-resident` when you want the Flutter session to stay open for hot reload.

The two native projects were created directly as Android Gradle and Xcode projects. To recreate the Flutter scaffold in a fresh project directory, use the module template.

```sh
flutter create --template=module --org com.example.addtoappdemo \
  --description "Shared Flutter module for the Android and iOS Add-to-App demo." \
  --no-pub flutter_module
```

`--template=module` gives Flutter the metadata it needs to embed the project later. `--org` sets the prefix for generated module identifiers. `--no-pub` defers dependency resolution until the maintained source and dependencies are in place. Use the checked-in sources when working with this repository.

### Keyboard behavior

Each field uses its toolkit's normal tap-to-focus behavior. Compose clears focus on unhandled taps outside the field. SwiftUI clears the field's `@FocusState` on taps to the form background. Flutter sets `TextField.onTapOutside` explicitly so a mobile touch unfocuses the field. Buttons remain tappable when the keyboard is open. [Compose focus](https://developer.android.com/develop/ui/compose/touch-input/focus/move-focus) · [SwiftUI FocusState](https://developer.apple.com/documentation/swiftui/focusstate/) · [Flutter TextField.onTapOutside](https://api.flutter.dev/flutter/material/TextField/onTapOutside.html)

## Shared channel contract

The channel name is `com.example.addtoappdemo/messages`. Both hosts and Dart use the default `StandardMethodCodec`. It encodes method names and arguments for requests, and success values or structured errors for replies. The `BinaryMessenger` carries these bytes on the named channel for the engine attached to this visit. Kotlin and Swift decode the payload to their local string types. Dart receives a Dart `String`. No JSON conversion is required. [Flutter platform channels](https://docs.flutter.dev/platform-integration/platform-channels) · [StandardMethodCodec API](https://api.flutter.dev/flutter/services/StandardMethodCodec-class.html)

| Method | Direction | Arguments | Success reply | Purpose |
| --- | --- | --- | --- | --- |
| `flutterReady` | Dart → Android or iOS | None | `null` after the next call is acknowledged | Tell the host that the Dart handler is installed. |
| `setInitialMessage` | Android or iOS → Dart | A `String`, including an empty string | `true` | Deliver the launch snapshot and acknowledge receipt. |
| `returnMessage` | Dart → Android or iOS | A `String`, including an empty string | `null` on acceptance | Accept the edit so the app can return to its native screen. |
| `cancelVisit` | Dart → Android or iOS | None | `null` | Close Flutter and keep the original native value. |

This sequence shows the entire round trip across either host. The next two sections show where the platform-specific navigation and cleanup occur.

```mermaid
sequenceDiagram
    participant Native as Native form
    participant Host as Activity or iOS coordinator
    participant Dart as Flutter module
    Native->>Host: Open Flutter with a snapshot of the field
    Host->>Host: Register handler on the new engine
    Dart->>Dart: Register setInitialMessage handler
    Dart->>Host: flutterReady()
    Host->>Dart: setInitialMessage(snapshot)
    Dart-->>Host: true
    Host-->>Dart: null
    Dart->>Dart: Show the prefilled form
    alt Submit the edit
        Dart->>Host: returnMessage(edited text)
        Host-->>Dart: null after accepting the edit
        alt Android
            Dart->>Host: SystemNavigator.pop()
            Host-->>Native: Deliver the activity result
        else iOS
            Host-->>Native: Call the return closure
            Native->>Native: Apply edit and dismiss the screen
        end
    else Cancel the visit
        Dart->>Host: cancelVisit()
        Host-->>Dart: null
        Host-->>Native: Close Flutter and keep the original text
    end
```

## Android message exchange

### Android initial message

```mermaid
sequenceDiagram
    participant Native as Android Compose
    participant Host as FlutterMessageActivity
    participant Dart as Dart entry point
    Native->>Host: Start activity with current text in Intent
    Host->>Host: Register channel handler during engine setup
    Host->>Dart: Start Dart
    Dart->>Dart: Initialize bindings and register setInitialMessage
    Dart->>Host: flutterReady()
    Host->>Dart: setInitialMessage(text)
    Dart->>Dart: Validate and store the String
    Dart-->>Host: true
    Host-->>Dart: Success
    Dart->>Dart: Build the first frame with the prefilled controller
```

Android registers its handler in `configureFlutterEngine`, before the new engine runs Dart. Dart registers the receiving handler before it calls `flutterReady`. The Android main thread starts the outbound call and receives its reply asynchronously. Dart's `await` lets its event loop handle `setInitialMessage` while the readiness reply is pending. Once both calls finish, `runApp` builds the form and `initState` seeds its `TextEditingController`. Each new visit uses the native field's value at the time of the tap.

Dart validates that the payload is a string. Android relays a channel error if the call fails or the acknowledgement is invalid. A standalone runner returns `MissingPluginException` for the readiness call, and the form opens empty. Other platform errors log the error code and also fall back to an empty form. Dart removes its startup handler after the handshake, the state disposes its controller on removal, and Android removes its channel handler in `cleanUpFlutterEngine`. [Flutter platform channels](https://docs.flutter.dev/platform-integration/platform-channels)

### Flutter-to-Android return

```mermaid
sequenceDiagram
    participant Dart as Flutter form
    participant Host as FlutterMessageActivity
    participant Native as Android Compose
    Dart->>Host: returnMessage(edited text)
    Host->>Host: Validate String and store RESULT_OK with text
    Host-->>Dart: Success
    Dart->>Host: SystemNavigator.pop()
    Host-->>Native: Android delivers activity result on finish
    Native->>Native: Update the existing field
```

Android's `MethodChannel` handler validates the decoded argument and stores it in a result `Intent`. Dart waits for the acknowledgement before calling `SystemNavigator.pop()`, so the result is available before the activity closes. The Compose form uses `rememberLauncherForActivityResult` with `StartActivityForResult`. Its callback applies the text only when the result is `RESULT_OK` and the extra contains a string. An empty string clears the field. Back before submission returns `RESULT_CANCELED` and leaves the original field value intact. [Android Activity Result API](https://developer.android.com/training/basics/intents/result)

The Flutter button is disabled while a return request is in flight. If the host rejects the call or no native handler is registered, Flutter keeps the edit and enables the button again. A `mounted` check guards state updates and dismissal after each asynchronous operation. The standalone module therefore keeps its field editable when its button is tapped.

## iOS message exchange

### iOS initial message

The iOS host reuses the same Dart startup methods and default codec as Android. When the user taps **Send to Flutter**, SwiftUI captures its field's current value in a new visit. The view wrapper's coordinator installs the `FlutterMethodChannel` handler on the new engine's messenger before UIKit loads the controller's view and starts Dart. Each visit owns a separate handler and engine. [FlutterMethodChannel API](https://api.flutter.dev/ios-embedder/interface_flutter_method_channel.html)

```mermaid
sequenceDiagram
    participant Native as SwiftUI form
    participant Host as Flutter screen coordinator
    participant Dart as Shared Dart module
    Native->>Host: Present Flutter full screen with current text
    Host->>Host: Register handler on the new controller's messenger
    Dart->>Dart: Initialize bindings and set handler
    Dart->>Host: flutterReady()
    Host->>Dart: setInitialMessage(text)
    Dart-->>Host: true
    Host-->>Dart: Success
    Dart->>Dart: Build the form with the prefilled controller
```

The iOS channel runs on the main thread by default. It forwards a Dart `FlutterError` or reports a missing or invalid acknowledgement. The coordinator removes the handler with `setMethodCallHandler(nil)` when SwiftUI dismantles the presentation. The handler holds the coordinator weakly so the channel and coordinator can be released.

### Flutter-to-iOS return

```mermaid
sequenceDiagram
    participant Dart as Flutter form
    participant Host as Flutter screen coordinator
    participant Native as SwiftUI form
    Dart->>Host: returnMessage(edited text)
    Host->>Host: Validate the String
    Host-->>Dart: Success
    Host->>Native: Pass edit through the return closure
    Native->>Native: Apply text and clear the active visit
    Native->>Host: Remove controller and channel handler
```

The coordinator accepts a string, acknowledges the method call, and invokes the SwiftUI return closure on the main actor. The closure verifies the active visit's identifier before applying the edit. It clears the visit to dismiss the full-screen presentation. Back invokes `cancelVisit`, so the coordinator completes the presentation with a nil value and SwiftUI keeps the existing native text. Dart calls `SystemNavigator.pop()` on Android only after a successful text submission.

## Technical concepts

A Flutter module is an embeddable Dart project. Its generated runners let it start independently during development, while the two native host projects supply the real application entry points and own navigation. Android compiles the shared module through Gradle source integration. An Android AAR is an alternative for delivering prebuilt artifacts to a host team that builds separately from the Flutter team. For iOS, this project generates a local Swift package with the Flutter artifacts from the same module source. Xcode then links and embeds those artifacts. [Android integration options](https://docs.flutter.dev/add-to-app/android/project-setup) · [iOS integration options](https://docs.flutter.dev/add-to-app/ios/project-setup)

These alternatives are included as a reference for deciding how to embed Flutter in a larger app.

| Concept | When it fits |
| --- | --- |
| `FlutterFragment` | Hosts Flutter in part of an Android activity whose navigation or surrounding UI also uses fragments. |
| `FlutterView` | Gives an Android host direct control of the rendering view. The host must manage more of its attachment, lifecycle, and input forwarding. |
| `EventChannel` | Exposes a native stream to Dart, such as live sensor updates, with subscription and cancellation hooks. |
| `BasicMessageChannel` | Exchanges values with a chosen message codec and optional replies, without method names. |
| Pigeon | Generates typed Dart and platform APIs from a shared definition. This is useful when maintaining a larger contract by hand becomes error-prone. |
| Dart FFI | Calls C-compatible native APIs from Dart, for example a library built around a C interface. |
| `FlutterEngineCache` | Stores running engines by ID so Android embedding components can look one up and attach it later. The host is responsible for managing the retained engine. |
| `FlutterEngineGroup` | Creates multiple engines that can share engine-level resources while each runs its own Dart isolate and application state. |

An on-demand engine starts when the user navigates to Flutter. A pre-warmed engine starts earlier, so it can run Dart before any Flutter view appears. Caching is separate from when startup happens. A host may retain an engine for reuse after its first on-demand launch. This demo creates the engine on demand and releases it on each exit. [Flutter Android screen options](https://docs.flutter.dev/add-to-app/android/add-flutter-screen) · [Flutter platform channels](https://docs.flutter.dev/platform-integration/platform-channels) · [Pigeon](https://pub.dev/packages/pigeon) · [Dart FFI](https://dart.dev/interop/c-interop) · [Multiple Flutter screens](https://docs.flutter.dev/add-to-app/multiple-flutters)

## Verification

### Manual verification

1. Launch either native host. Enter `Hello from Native` and tap **Send to Flutter**. Check that the existing Flutter field already contains the message.
2. Replace it with `Hello from Flutter` and tap **Send to Native**. Check that the host closes Flutter and populates its original text field.
3. Open Flutter again. Check that it starts with the last accepted value. Repeat with punctuation and a string such as `Café — नमस्ते 👋`. Clear the Flutter field and submit it to verify that an empty message clears the native field.
4. Start another visit, edit the Flutter text, then cancel the visit. Tap the Flutter Back button. Android system Back also works after the keyboard closes. Check that the native field still contains its previous value.
5. On the native and Flutter screens, tap the text field and confirm the keyboard opens. Tap a blank area outside it and confirm the keyboard closes and the text stays in the field.
6. Run Flutter directly with `flutter run`. Check that the form starts empty, accepts edits, and keeps the text when **Send to Native** is tapped.

### Results

| Check | Result |
| --- | --- |
| Android debug APK with Flutter source integration | Built and installed on the API 37 emulator. Inspected the APK to confirm the Dart bundle and all three engine binaries. |
| Android bidirectional message exchange | Verified the example round trip, repeated presentations, punctuation, empty return, and Back cancellation. An accessibility-driven emulator test also verified Unicode in both directions using accented Latin, Devanagari, and emoji. |
| iOS Debug app with the Flutter Swift package | Built and launched on the iPhone 18 Pro simulator running iOS 27.3. The app bundle contained the Flutter engine and Dart assets. |
| iOS bidirectional message exchange | Verified SwiftUI prefill, edited text returning to SwiftUI, dismissal on submission, and reopening with the last returned value. Earlier simulator runs, before the switch to full-screen presentation, verified empty return and a Unicode round trip. |
| Full-screen presentation, Back, and keyboard | Verified on both the API 37 emulator and the iOS 27.3 simulator. Tapping the field opened the keyboard and tapping a blank area hid it on both the native and Flutter screens. The Flutter Back button preserved the native text. A subsequent submission updated the original native field. |
| Flutter analyzer and widget tests | Analysis reported no issues and all five cases passed. The tests cover prefill, Unicode payloads, platform-specific dismissal after acknowledgement, touch focus, the Back request, and preserving edits when a mocked host rejects the call or is absent. |
| Flutter standalone Android runner | On the API 37 emulator, the form started empty and accepted edits. **Send to Native** kept the standalone form open and preserved the edit. |
| Flutter standalone iOS runner | On the iOS 27.3 simulator, the form started empty, accepted editing, and kept the text and form open after **Send to Native**. |

Physical-device runs and host release builds remain unverified. The minimum deployment targets are build settings. The checks above ran on the listed emulator and simulator versions.

### Potential future improvements

Verify release builds and keyboard behavior on physical devices, add a repeatable native UI test for the cross-platform scenarios, and measure time to the first Flutter frame before evaluating any engine reuse.

## Troubleshooting

- **Android build runs out of Java heap at `:app:mergeExtDexDebug`.** The first host build failed while D8 merged dependency bytecode. The project's `android_host/gradle.properties` sets `org.gradle.jvmargs=-Xmx2g -Dfile.encoding=UTF-8`. The debug build passed with that heap setting. Git ignores JVM heap dumps.
- **Gradle reports that Flutter's plugin added a Maven repository.** This warning comes from the plugin adding a project-level repository while the host prefers its centralized repository list. The same engine repository is declared in the host settings, and the debug build succeeded.
- **Xcode warns about traditional headermaps.** The initial host build used Xcode's legacy header search default. `ALWAYS_SEARCH_USER_PATHS = NO` in `ios_host/Config.xcconfig` resolved the warning on Xcode 27.3.
- **Flutter reports that Swift Package Manager is disabled.** A user-level Flutter preference initially blocked package generation. The module now enables the feature in `flutter.config.enable-swift-package-manager` in `pubspec.yaml`, scoped to this project.
- **The iOS simulator reports `Library not loaded: @rpath/App.framework/App`.** The framework was embedded, but the app was missing the runtime search path. [Config.xcconfig](ios_host/Config.xcconfig) adds `@executable_path/Frameworks` to `LD_RUNPATH_SEARCH_PATHS`, so the installed app can load both Flutter frameworks.
- **Xcode ignores an arm64 package object while linking x86_64.** This happened when the iOS host built for both simulator architectures during a Debug build. The project now builds Debug for the selected simulator's active architecture, aligning the host and package objects.
- **Swift 6 rejects `FlutterMethodNotImplemented` as shared mutable state.** Flutter's Objective-C header exposes the sentinel as an imported global. [FlutterMessageView.swift](ios_host/IOSHost/FlutterMessageView.swift) uses `@preconcurrency import Flutter` for that SDK import. The host still builds in Swift 6 language mode.
- **The standalone form opens blank and keeps the edit on submit.** Its generated runner has no handler for this demo's channel. Dart catches the resulting `MissingPluginException`. If the same behavior appears inside a native host, check registration on the engine actually rendering the screen, then compare the channel and method names on both sides.
- **The native host opens Flutter with a blank field after a handshake error.** Compare the launch snapshot, the `String` argument to `setInitialMessage`, and its `true` acknowledgement. Dart logs the platform error code while keeping the user's text out of the log.

## Interview preparation

**What is Add-to-App, and when would you use it?** It embeds Flutter in an existing native application. A team can introduce a shared feature gradually, keep existing native screens and routing, and validate adoption one flow at a time. It adds a second UI runtime and requires coordination across application builds and lifecycles.

**How is the module packaged into Android and iOS?** Android Gradle registers the module as a source dependency, compiles Dart, and packages its assets and Flutter engine binaries in the APK. The iOS process generates a local Swift package containing the Flutter artifacts, then Xcode links and embeds them in the SwiftUI app.

**What is the difference between `FlutterEngine`, `FlutterActivity`, and `FlutterViewController`?** The engine runs the Dart isolate and provides rendering and platform messaging. The activity is Android's native screen for Flutter. The view controller is the UIKit equivalent and can be embedded in SwiftUI using `UIViewControllerRepresentable`. An engine can run without a visible screen if its owner configures a lifecycle that allows it.

**What do `DartExecutor` and `BinaryMessenger` do?** On Android, the executor starts a Dart entry point in its engine. The messenger is the byte-level transport for named channels on that engine. A method channel sits above the messenger and translates named calls, arguments, and replies.

**How do native code and Dart call each other?** Each side can register a method handler and invoke methods on the other side. The receiving handler decodes the argument, performs the operation, and replies once. Here Dart calls `flutterReady` and `returnMessage`, and native calls `setInitialMessage` while Dart awaits its readiness reply.

**How do you prevent initialization races?** Host code installs its handler during engine or controller setup. Dart installs its handler before announcing readiness. The host replies to readiness only after Dart acknowledges the initial string. That gives the first Flutter frame a deterministic initial value without relying on a delay.

**Does waiting on the readiness reply block the renderer or native main thread?** Both channel calls are asynchronous. Dart's `await` suspends the calling function so the isolate can handle the incoming method call. Android and iOS use their default main-thread channel handlers in this demo. Work that takes appreciable time should move off the UI thread, with UI state changes returning to the proper main thread or actor.

**What happens when an engine is destroyed?** The engine's Dart execution and messaging context end. References to its old messenger or callbacks belong to the closed visit. The process-wide Flutter runtime can stay initialized, and a later engine gets its own isolate. This project clears native handlers during teardown and guards asynchronous UI updates against a closed screen.

**Why use a new engine on every visit? Would you pre-warm or cache it?** A new engine gives each presentation a straightforward lifetime and fresh Dart state. For a frequently opened production feature, measure launch time and memory, then consider starting an engine early or retaining it. A retained engine requires explicit rules for ownership, state reset, routing, and cleanup.

**How would you manage multiple Flutter screens or surfaces?** Related Flutter screens can share a Flutter navigator and engine. Independent native presentations can use separate engines when they need isolated state. An engine group can share resources across engines, while each engine still needs its own channel registration and lifecycle.

**When would you choose `MethodChannel`, `EventChannel`, `BasicMessageChannel`, or Pigeon?** Use a method channel for named request and reply operations, an event channel for a stream, a basic message channel for an exchange of values, and Pigeon when a generated typed contract is valuable. Four small methods keep this example's handwritten contract easy to inspect.

**How does the native screen receive a result without losing its current text on Back?** The original value stays in native state. Android sends the accepted edit in an activity result and treats Back as a cancellation. SwiftUI accepts edits through the closure for the active visit, updates its state, and dismisses the full-screen presentation. Both platforms preserve the existing field when the visit ends before submission.

**When should you use Flutter navigation versus native navigation?** Use native navigation to enter or leave a Flutter presentation owned by the host. Flutter's navigator can manage routes inside a multi-screen Flutter feature. This demo has one Flutter route. Its Android dismissal asks the embedding to finish the activity, and SwiftUI dismisses its own full-screen view on iOS.

**How do you handle platform errors and invalid data?** Use structured errors for invalid arguments or failed operations, handle unimplemented methods separately, and keep user input available for retry. An empty string is valid here. A wrong argument type is an error. A missing startup handler selects the editable standalone fallback, and a failed submission keeps the edited text in the Flutter form.

**Why omit additional state management and an app delegate for this demo?** The native views own one accepted value and Flutter owns one active edit, so local state covers the flow. The iOS embedding handles the Flutter controller lifecycle directly, and there are no plugins that need app delegate registration in the host. A larger app should assess plugin registration and scene lifecycle requirements against the plugins it uses.

**What are the tradeoffs of Add-to-App?** It enables shared UI and incremental migration. In exchange, the app ships Flutter libraries and assets, runs another UI runtime, and tests the boundary between Flutter and native code. Measure package size, first-frame time, and memory on representative devices before deciding where to use it.

## References

- [Flutter Add-to-App overview](https://docs.flutter.dev/add-to-app)
- [Flutter Android source integration](https://docs.flutter.dev/add-to-app/android/project-setup)
- [Flutter iOS integration](https://docs.flutter.dev/add-to-app/ios/project-setup)
- [Flutter platform channels](https://docs.flutter.dev/platform-integration/platform-channels)
- [Flutter engine startup, performance, and memory](https://docs.flutter.dev/add-to-app/performance)
- [Multiple Flutter screens and engine groups](https://docs.flutter.dev/add-to-app/multiple-flutters)
- [Flutter supported deployment platforms](https://docs.flutter.dev/reference/supported-platforms)
- [Flutter Material UI package migration](https://docs.flutter.dev/release/breaking-changes/material-ui-and-cupertino-ui)
- [Android Gradle Plugin 9.5 release notes](https://developer.android.com/build/releases/agp-9-5-0-release-notes)
- [Jetpack Compose BOM](https://developer.android.com/develop/ui/compose/bom)
- [Xcode 27.3 release notes](https://developer.apple.com/documentation/xcode-release-notes/xcode-27_3-release-notes)

## Author and license

Maintained by [dharambudh1](https://github.com/dharambudh1).

License selection is deferred.
