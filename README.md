# Flutter Add-to-App Demo

A hands-on demo of embedding one Flutter module in two native applications. The Android host uses Kotlin and Jetpack Compose, and the iOS host uses Swift and SwiftUI. The finished demo will pass text from each host to Flutter, let the user edit it, and return the result to the same native text field.

Flutter Add-to-App lets an existing application keep its native entry point and adopt Flutter for selected screens. A team can use it to share a new onboarding flow or settings screen across platforms while keeping its existing application and navigation. This project starts with empty native hosts so the integration is easy to see and reproduce. [Flutter Add-to-App overview](https://docs.flutter.dev/add-to-app)

## Contents

- [Project status](#project-status)
- [Project structure](#project-structure)
- [Verified toolchain](#verified-toolchain)
- [Run the standalone projects](#run-the-standalone-projects)
- [Android message exchange](#android-message-exchange)
- [iOS message exchange](#ios-message-exchange)
- [Verification](#verification)
- [Troubleshooting](#troubleshooting)
- [References](#references)
- [Author and license](#author-and-license)

## Project status

The Android host builds the shared Flutter module from source and presents it from a Compose form. The iOS host embeds the same module through Swift Package Manager and presents it in a SwiftUI sheet. Both hosts prefill Flutter from the native field, receive the edited text, and put it back into that same native field.

| Milestone | Status |
| --- | --- |
| Fresh Android host, iOS host, and Flutter module | Built and launched independently |
| Android source integration with `FlutterActivity` | Build, launch, and navigation verified on the API 37 emulator |
| Android bidirectional `MethodChannel` | Round trip verified on the API 37 emulator |
| iOS integration with `FlutterViewController` | Swift package embedding, Flutter presentation, and dismissal verified on the iOS 27.3 simulator |
| iOS bidirectional `FlutterMethodChannel` | Round trip verified on the iOS 27.3 simulator |
| Final cross-platform verification and demo screenshots | Pending |

Type a message in the native text field, tap **Send to Flutter**, edit the prefilled text in Flutter, and tap **Send to Native**. The return updates the existing native field. Canceling a visit keeps its original value.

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
├── .gitignore
└── README.md
```

- **Android host.** [Gradle settings](android_host/settings.gradle.kts) pin AGP, select repositories, and register `:app` and the generated `:flutter` library. The [app build script](android_host/app/build.gradle.kts) declares Kotlin, Compose, SDK settings, and the Flutter project dependency. [Gradle properties](android_host/gradle.properties) configure AndroidX and the build JVM. The [manifest](android_host/app/src/main/AndroidManifest.xml) declares the launcher and Flutter activities and references [string resources](android_host/app/src/main/res/values/strings.xml). [MainActivity](android_host/app/src/main/kotlin/com/example/addtoappdemo/android/MainActivity.kt) attaches the Compose form. [FlutterMessageActivity](android_host/app/src/main/kotlin/com/example/addtoappdemo/android/FlutterMessageActivity.kt) owns the Flutter screen and its Android channel handler. The Gradle wrapper pins the Gradle version independently of any system installation.
- **iOS host.** The [Xcode project](ios_host/IOSHost.xcodeproj/project.pbxproj) defines the application target, source membership, build phases, and local `FlutterNativeIntegration` package reference. The [shared scheme](ios_host/IOSHost.xcodeproj/xcshareddata/xcschemes/IOSHost.xcscheme) prepares the package and defines which target Xcode builds and launches. [Config.xcconfig](ios_host/Config.xcconfig) holds the package location, framework search path, deployment target, language mode, bundle identifier, and generated Info.plist settings. [IOSHostApp](ios_host/IOSHost/IOSHostApp.swift) declares the SwiftUI entry point and window scene. [ContentView](ios_host/IOSHost/ContentView.swift) owns the native form and sheet state. [FlutterMessageView](ios_host/IOSHost/FlutterMessageView.swift) adapts `FlutterViewController` to SwiftUI and owns the iOS channel handler for each sheet.
- **Flutter module.** [pubspec.yaml](flutter_module/pubspec.yaml) specifies the Dart SDK, dependencies, and module identifiers. [pubspec.lock](flutter_module/pubspec.lock) records the exact resolution. [lib/main.dart](flutter_module/lib/main.dart) initializes Flutter and starts the Dart widget tree with the text received by [message_channel.dart](flutter_module/lib/message_channel.dart). [analysis_options.yaml](flutter_module/analysis_options.yaml) configures linting. The [widget test](flutter_module/test/widget_test.dart) verifies the field is prefilled and editable.
- **Generated files.** Flutter maintains `.metadata` and regenerates the module's hidden `.android/` and `.ios/` platform runners. Those runners make `flutter run` possible independently of the native hosts. Keep edits in the maintained Dart sources or native host projects. The [root ignore rules](.gitignore) and the project-level rules exclude generated runners, local build outputs, caches, and signing material. The module metadata, dependency lockfile, Gradle wrapper, Xcode project, and shared scheme belong in the repository.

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

Tap **Send to Flutter** to open the Flutter form with the current native text. The host uses `FlutterActivity.NewEngineIntentBuilder` to launch its registered `FlutterMessageActivity` subclass with a fresh engine and the current text in an Android intent extra. The manifest declares the screen for internal launches and lists configuration changes delegated to Flutter. The parent activity starts Dart and owns engine cleanup. **Send to Native** sends the edited text and requests dismissal after Android acknowledges it. Android Back cancels an unsubmitted edit once the keyboard is closed. Compose keeps the native text in `rememberSaveable`. [Flutter activity setup](https://docs.flutter.dev/add-to-app/android/add-flutter-screen) · [SystemNavigator.pop](https://api.flutter.dev/flutter/services/SystemNavigator/pop.html)

```mermaid
flowchart LR
    A["Native Compose form"] -->|"Send to Flutter"| B["FlutterActivity starts a new engine"]
    B --> C["Dart displays the Flutter form"]
    C -->|"Send to Native"| D["Return edited text"]
    C -->|"Android Back"| E["Cancel and keep native text"]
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

Tap **Send to Flutter** to present the Flutter form. SwiftUI's `.sheet(item:)` follows an optional `@State` value that holds an identifiable visit and its text snapshot. `UIViewControllerRepresentable` creates the UIKit `FlutterViewController` when the sheet opens. That controller implicitly creates an engine for the visit using the bundled Dart project. On return, SwiftUI updates the field and clears the sheet item, which removes the controller. The engine uses Flutter's default of stopping once detached. The SwiftUI `WindowGroup` supplies the native scene lifecycle. [Flutter iOS screen presentation](https://docs.flutter.dev/add-to-app/ios/add-flutter-screen) · [SwiftUI UIKit interoperability](https://developer.apple.com/documentation/swiftui/uiviewcontrollerrepresentable)

```mermaid
flowchart LR
    A["Native SwiftUI form"] -->|"Send to Flutter"| B["SwiftUI presents a sheet"]
    B --> C["Create FlutterViewController and engine"]
    C --> D["Render the shared Flutter form"]
    D -->|"Send to Native"| R["Apply the returned text"]
    D -->|"System dismissal"| E["SwiftUI removes the sheet"]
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

## Android message exchange

The channel name is `com.example.addtoappdemo/messages`. Both sides use the default `StandardMethodCodec`. It encodes method names, values, and reply envelopes as bytes. The `BinaryMessenger` sends those bytes between Android and Dart for the engine attached to this visit.

| Method | Direction | Arguments | Success reply | Purpose |
| --- | --- | --- | --- | --- |
| `flutterReady` | Dart → Android or iOS | None | `null` after the next call is acknowledged | Tell the host that the Dart handler is installed. |
| `setInitialMessage` | Android or iOS → Dart | A `String`, including an empty string | `true` | Deliver the launch snapshot and acknowledge receipt. |
| `returnMessage` | Dart → Android or iOS | A `String`, including an empty string | `null` on acceptance | Accept the edit so the app can return to its native screen. |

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

The iOS host reuses the same Dart startup methods and default codec as Android. When the user taps **Send to Flutter**, SwiftUI captures its field's current value in a new sheet item. The view wrapper's coordinator installs the `FlutterMethodChannel` handler on the new engine's messenger before UIKit loads the controller's view and starts Dart. Each visit owns a separate handler and engine. [FlutterMethodChannel API](https://api.flutter.dev/ios-embedder/interface_flutter_method_channel.html)

```mermaid
sequenceDiagram
    participant Native as SwiftUI form
    participant Host as Flutter sheet coordinator
    participant Dart as Shared Dart module
    Native->>Host: Present sheet with current text
    Host->>Host: Register handler on the new controller's messenger
    Dart->>Dart: Initialize bindings and set handler
    Dart->>Host: flutterReady()
    Host->>Dart: setInitialMessage(text)
    Dart-->>Host: true
    Host-->>Dart: Success
    Dart->>Dart: Build the form with the prefilled controller
```

The iOS channel runs on the main thread by default. It forwards a Dart `FlutterError` or reports a missing or invalid acknowledgement. The coordinator removes the handler with `setMethodCallHandler(nil)` when SwiftUI dismantles the sheet. The handler holds the coordinator weakly so the channel and coordinator can be released.

### Flutter-to-iOS return

```mermaid
sequenceDiagram
    participant Dart as Flutter form
    participant Host as Flutter sheet coordinator
    participant Native as SwiftUI form
    Dart->>Host: returnMessage(edited text)
    Host->>Host: Validate the String
    Host-->>Dart: Success
    Host->>Native: Pass edit through the return closure
    Native->>Native: Apply text and clear the active sheet item
    Native->>Host: Remove controller and channel handler
```

The coordinator accepts a string, acknowledges the method call, and invokes the SwiftUI return closure on the main actor. The closure verifies the sheet's identifier before applying the edit. Clearing that sheet item lets SwiftUI dismiss the presentation it owns. Dart only calls `SystemNavigator.pop()` for the Android activity. If the iOS sheet is canceled before submission, SwiftUI clears the sheet item and the native message stays in its separate state.

## Verification

| Check | Result |
| --- | --- |
| Android debug APK with Flutter source integration | Built and installed on the API 37 emulator. Inspected the APK to confirm the Dart bundle and all three engine binaries. |
| Android bidirectional message exchange | On the API 37 emulator, **Hello from Native** prefilled Flutter and **Hello from Flutter** updated the Android field. Repeated launches preserved punctuation in both directions. Returning an empty string cleared the native field. Back discarded an unsubmitted edit and preserved the original native text. |
| Native iOS Debug app with the Flutter Swift package | Built, installed, and launched on the iPhone 18 Pro simulator running iOS 27.3. Verified that the app bundle contained the engine and Dart assets and the screen showed **iOS host**. |
| iOS Flutter navigation | On the iPhone 18 Pro simulator, opened Flutter from SwiftUI, entered a draft, and dismissed with Escape. The native text was preserved, and reopening Flutter displayed a fresh field. Drag-to-dismiss is unverified. |
| iOS initial message | On the same simulator, verified **Hello from Native**, Unicode text, and an empty string populated the Flutter field on successive visits. Dismissing the sheet preserved the native value. |
| iOS return and repeat navigation | On the same simulator, an empty submission cleared SwiftUI's field, and an edit containing Devanagari and emoji replaced the original text. Both submissions dismissed the sheet. Reopening Flutter used the last returned value, and canceling a subsequent unsubmitted edit preserved that value. |
| Flutter analyzer and widget tests | Analysis reported no issues. Four cases passed, covering prefill and editing, Unicode in the return call, platform-specific dismissal after acknowledgement, and retaining edits after a missing or rejected host call. |
| Flutter standalone Android runner | On the API 37 emulator, the form started empty and accepted edits. **Send to Native** kept the standalone form open and preserved the edit. |
| Flutter standalone iOS runner | Phase 1 startup screen built and launched successfully on the iOS 27.3 simulator. The updated channel startup has been verified on Android. |

Physical devices, host release builds, a Unicode round trip through the Android host, and touch swipe dismissal on iOS are unverified at this stage. The minimum deployment targets describe configured support floors. Runtime checks above used the listed emulator and simulator versions.

## Troubleshooting

- **Android build runs out of Java heap at `:app:mergeExtDexDebug`.** The first host build failed while D8 merged dependency bytecode. The project's `android_host/gradle.properties` sets `org.gradle.jvmargs=-Xmx2g -Dfile.encoding=UTF-8`. The debug build passed with that heap setting. Git ignores JVM heap dumps.
- **Gradle reports that Flutter's plugin added a Maven repository.** This warning comes from the plugin adding a project-level repository while the host prefers its centralized repository list. The same engine repository is declared in the host settings, and the debug build succeeded.
- **Xcode warns about traditional headermaps.** The initial host build used Xcode's legacy header search default. `ALWAYS_SEARCH_USER_PATHS = NO` in `ios_host/Config.xcconfig` resolved the warning on Xcode 27.3.
- **Flutter reports that Swift Package Manager is disabled.** A user-level Flutter preference initially blocked package generation. The module now enables the feature in `flutter.config.enable-swift-package-manager` in `pubspec.yaml`, scoped to this project.
- **The iOS simulator reports `Library not loaded: @rpath/App.framework/App`.** The framework was embedded, but the app was missing the runtime search path. [Config.xcconfig](ios_host/Config.xcconfig) adds `@executable_path/Frameworks` to `LD_RUNPATH_SEARCH_PATHS`, so the installed app can load both Flutter frameworks.
- **Xcode ignores an arm64 package object while linking x86_64.** This happened when the iOS host built for both simulator architectures during a Debug build. The project now builds Debug for the selected simulator's active architecture, aligning the host and package objects.
- **Swift 6 rejects `FlutterMethodNotImplemented` as shared mutable state.** Flutter's Objective-C header exposes the sentinel as an imported global. [FlutterMessageView.swift](ios_host/IOSHost/FlutterMessageView.swift) uses `@preconcurrency import Flutter` for that SDK import. The host still builds in Swift 6 language mode.

## References

- [Flutter Add-to-App overview](https://docs.flutter.dev/add-to-app)
- [Flutter Android source integration](https://docs.flutter.dev/add-to-app/android/project-setup)
- [Flutter iOS integration](https://docs.flutter.dev/add-to-app/ios/project-setup)
- [Flutter platform channels](https://docs.flutter.dev/platform-integration/platform-channels)
- [Flutter supported deployment platforms](https://docs.flutter.dev/reference/supported-platforms)
- [Flutter Material UI package migration](https://docs.flutter.dev/release/breaking-changes/material-ui-and-cupertino-ui)
- [Android Gradle Plugin 9.5 release notes](https://developer.android.com/build/releases/agp-9-5-0-release-notes)
- [Jetpack Compose BOM](https://developer.android.com/develop/ui/compose/bom)
- [Xcode 27.3 release notes](https://developer.apple.com/documentation/xcode-release-notes/xcode-27_3-release-notes)

## Author and license

Maintained by [dharambudh1](https://github.com/dharambudh1).

License selection is deferred.
