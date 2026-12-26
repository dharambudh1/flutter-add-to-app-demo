plugins {
    // AGP packages the APK and compiles Kotlin through its built-in Kotlin support.
    // settings.gradle.kts pins the version used by this app and the Flutter library.
    id("com.android.application")

    // This compiler plugin transforms @Composable functions so Compose can update the UI.
    // It also brings the matching Kotlin Gradle plugin onto AGP's plugin classpath.
    id("org.jetbrains.kotlin.plugin.compose") version "2.5.0"
}

android {
    // The namespace is the package for generated Android classes such as R.
    namespace = "com.example.addtoappdemo.android"

    // The installed Android 17 SDK supplies the APIs used when compiling the host.
    compileSdk {
        version = release(37)
    }

    defaultConfig {
        // Android uses this identifier to install, launch, and update the app.
        applicationId = "com.example.addtoappdemo.android"

        // API 24 matches the minimum in the installed Flutter SDK's Android template.
        minSdk = 24

        // Target the Android 17 base release to opt into its current platform behavior.
        targetSdk = 37

        // Android compares the integer for updates and exposes the string to users.
        versionCode = 1
        versionName = "0.1.0"

        // An ABI identifies a native CPU binary format. Package only the formats
        // Flutter ships so Android never selects an ABI missing the engine library.
        ndk {
            abiFilters += listOf("armeabi-v7a", "arm64-v8a", "x86_64")
        }
    }

    // Explicit Java 17 settings match Flutter's Android source integration requirements.
    // AGP's built-in Kotlin uses the Java target by default, keeping the bytecode targets aligned.
    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    // Enable Compose support in this Android application module.
    buildFeatures {
        compose = true
    }
}

dependencies {
    // The Compose Bill of Materials supplies compatible versions for the Compose libraries.
    // This release supports SDK 37.0. Newer BOMs require a newer minor SDK.
    implementation(platform("androidx.compose:compose-bom:2026.09.00"))

    // Activity Compose connects a standard Android activity to a Compose UI tree.
    implementation("androidx.activity:activity-compose:1.13.1")

    // Material 3 provides the theme, surface, and text used by the smoke-test screen.
    implementation("androidx.compose.material3:material3")

    // Build the shared Dart module from source as part of the host Gradle build.
    // Gradle selects the matching Android library variant for each host build type.
    implementation(project(":flutter"))
}
