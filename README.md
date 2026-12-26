# Flutter Add-to-App Demo

A hands-on demo of embedding one Flutter module in two native applications. The Android host uses Kotlin and Jetpack Compose, and the iOS host uses Swift and SwiftUI. The finished demo will pass text from each host to Flutter, let the user edit it, and return the result to the same native text field.

Flutter Add-to-App lets an existing application keep its native entry point and adopt Flutter for selected screens. A team can use it to share a new onboarding flow or settings screen across platforms while keeping its existing application and navigation. This project starts with empty native hosts so the integration is easy to see and reproduce. [Flutter Add-to-App overview](https://docs.flutter.dev/add-to-app)

## Contents

- [Project status](#project-status)
- [Project structure](#project-structure)
- [Verified toolchain](#verified-toolchain)
- [Run the standalone projects](#run-the-standalone-projects)
- [Verification](#verification)
- [Troubleshooting](#troubleshooting)
- [References](#references)
- [Author and license](#author-and-license)

## Project status

The Android host builds the Flutter module from source and opens it from a native Compose form. Both screens accept text. The Flutter action and Android Back both return to the Compose form. Passing text between the screens is the next milestone.

| Milestone | Status |
| --- | --- |
| Fresh Android host, iOS host, and Flutter module | Built and launched independently |
| Android source integration with `FlutterActivity` | Build, launch, and navigation verified on the API 37 emulator |
| Android bidirectional `MethodChannel` | Pending |
| iOS integration with `FlutterViewController` | Pending |
| iOS bidirectional `FlutterMethodChannel` | Pending |
| End-to-end tests and demo screenshots | Pending |

The finished flow will be the same on both platforms. Type a message in the native text field, tap **Send to Flutter**, edit the prefilled text in Flutter, and tap **Send to Native**. The return should update the existing native field. Back navigation or dismissal should preserve its original value.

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
│           ├── kotlin/com/example/addtoappdemo/android/MainActivity.kt
│           └── res/values/strings.xml
├── ios_host/
│   ├── .gitignore
│   ├── Config.xcconfig
│   ├── IOSHost.xcodeproj/
│   │   ├── project.pbxproj
│   │   └── xcshareddata/xcschemes/IOSHost.xcscheme
│   └── IOSHost/
│       ├── IOSHostApp.swift
│       └── ContentView.swift
├── flutter_module/
│   ├── .gitignore
│   ├── .metadata
│   ├── README.md
│   ├── analysis_options.yaml
│   ├── pubspec.yaml
│   ├── pubspec.lock
│   ├── lib/main.dart
│   └── test/widget_test.dart
├── .gitignore
└── README.md
```

- **Android host.** [Gradle settings](android_host/settings.gradle.kts) pin AGP, select repositories, and register `:app` and the generated `:flutter` library. The [app build script](android_host/app/build.gradle.kts) declares Kotlin, Compose, SDK settings, and the Flutter project dependency. [Gradle properties](android_host/gradle.properties) configure AndroidX and the build JVM. The [manifest](android_host/app/src/main/AndroidManifest.xml) declares the launcher activity and references [string resources](android_host/app/src/main/res/values/strings.xml). [MainActivity](android_host/app/src/main/kotlin/com/example/addtoappdemo/android/MainActivity.kt) uses `setContent` to attach the native Compose UI. The Gradle wrapper pins the Gradle version independently of any system installation.
- **iOS host.** The [Xcode project](ios_host/IOSHost.xcodeproj/project.pbxproj) defines the application target, source membership, and build phases. The [shared scheme](ios_host/IOSHost.xcodeproj/xcshareddata/xcschemes/IOSHost.xcscheme) defines which target Xcode builds and launches. [Config.xcconfig](ios_host/Config.xcconfig) holds deployment, language mode, bundle identifier, and generated Info.plist settings. [IOSHostApp](ios_host/IOSHost/IOSHostApp.swift) declares the SwiftUI entry point and window scene. [ContentView](ios_host/IOSHost/ContentView.swift) renders the native startup screen.
- **Flutter module.** [pubspec.yaml](flutter_module/pubspec.yaml) specifies the Dart SDK, dependencies, and module identifiers. [pubspec.lock](flutter_module/pubspec.lock) records the exact resolution. [lib/main.dart](flutter_module/lib/main.dart) starts the Dart widget tree. [analysis_options.yaml](flutter_module/analysis_options.yaml) configures linting. The [widget test](flutter_module/test/widget_test.dart) checks the standalone screen.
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

Tap **Send to Flutter** to open the Flutter form. The host builds an explicit Android intent with `FlutterActivity.withNewEngine()`, which gives each launch its own engine. The manifest registers the activity for internal launches and declares the configuration changes Flutter handles. `FlutterActivity` starts Dart and owns engine cleanup. **Send to Native** currently calls Flutter's `SystemNavigator.pop()` to finish that Android activity. Android Back also finishes it when the keyboard is closed. Compose keeps the current native text in `rememberSaveable`. [Flutter activity setup](https://docs.flutter.dev/add-to-app/android/add-flutter-screen) · [SystemNavigator.pop](https://api.flutter.dev/flutter/services/SystemNavigator/pop.html)

```mermaid
flowchart LR
    A["Native Compose form"] -->|"Send to Flutter"| B["FlutterActivity starts a new engine"]
    B --> C["Dart displays the Flutter form"]
    C -->|"Send to Native or Android Back"| D["FlutterActivity finishes"]
    D -->|"Activity releases its engine"| A
```

### iOS host

```sh
cd ios_host
xcrun simctl list devices booted
IOS_SIMULATOR_ID='your-booted-simulator-id'
xcodebuild -project IOSHost.xcodeproj -scheme IOSHost -configuration Debug \
  -destination "id=$IOS_SIMULATOR_ID" -derivedDataPath DerivedData CODE_SIGNING_ALLOWED=NO build
xcrun simctl install "$IOS_SIMULATOR_ID" DerivedData/Build/Products/Debug-iphonesimulator/IOSHost.app
xcrun simctl launch "$IOS_SIMULATOR_ID" com.example.addtoappdemo.ios
```

`xcodebuild` builds the shared Debug scheme for the selected simulator. The signing override applies to this simulator build. The expected screen reads **iOS host**. From Xcode, you can open `IOSHost.xcodeproj`, choose the shared `IOSHost` scheme and a simulator, then run the app.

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

## Verification

| Check | Result |
| --- | --- |
| Android debug APK with Flutter source integration | Built and installed on the API 37 emulator. Inspected the APK to confirm the Dart bundle and all three engine binaries. |
| Android navigation | Entered **Hello from Native**, opened Flutter, edited its empty field, returned via **Send to Native**, and verified the native text was preserved. Reopened Flutter, verified an empty field, and checked that system Back also preserved native text. |
| Native iOS Debug app | Built and launched on an iPhone 18 Pro simulator running iOS 27.3. The screen showed **iOS host**. |
| Flutter analyzer and widget test | Analysis reported no issues. The editable Flutter form test passed. |
| Flutter standalone runners | Phase 1 startup screen built and launched successfully on both the API 37 emulator and the iOS 27.3 simulator. The updated form has been tested in the Android host and in the widget test. |

Physical devices, release builds, iOS host embedding, and text exchange are unverified at this stage. The minimum deployment targets describe configured support floors. Runtime checks above used the listed emulator and simulator versions.

## Troubleshooting

- **Android build runs out of Java heap at `:app:mergeExtDexDebug`.** The first host build failed while D8 merged dependency bytecode. The project's `android_host/gradle.properties` sets `org.gradle.jvmargs=-Xmx2g -Dfile.encoding=UTF-8`. The debug build passed with that heap setting. Git ignores JVM heap dumps.
- **Gradle reports that Flutter's plugin added a Maven repository.** This warning comes from the plugin adding a project-level repository while the host prefers its centralized repository list. The same engine repository is declared in the host settings, and the debug build succeeded.
- **Xcode warns about traditional headermaps.** The initial host build used Xcode's legacy header search default. `ALWAYS_SEARCH_USER_PATHS = NO` in `ios_host/Config.xcconfig` resolved the warning on Xcode 27.3.
- **Flutter reports that Swift Package Manager is disabled.** This message was observed with the local Flutter CLI configuration. The standalone iOS runner built and launched successfully on that machine. The iOS host's dependency integration will be validated during the iOS Add-to-App phase.

## References

- [Flutter Add-to-App overview](https://docs.flutter.dev/add-to-app)
- [Flutter Android source integration](https://docs.flutter.dev/add-to-app/android/project-setup)
- [Flutter iOS integration](https://docs.flutter.dev/add-to-app/ios/project-setup)
- [Flutter supported deployment platforms](https://docs.flutter.dev/reference/supported-platforms)
- [Flutter Material UI package migration](https://docs.flutter.dev/release/breaking-changes/material-ui-and-cupertino-ui)
- [Android Gradle Plugin 9.5 release notes](https://developer.android.com/build/releases/agp-9-5-0-release-notes)
- [Jetpack Compose BOM](https://developer.android.com/develop/ui/compose/bom)
- [Xcode 27.3 release notes](https://developer.apple.com/documentation/xcode-release-notes/xcode-27_3-release-notes)

## Author and license

Maintained by [dharambudh1](https://github.com/dharambudh1).

License selection is pending repository setup.
