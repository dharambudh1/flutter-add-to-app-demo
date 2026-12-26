// Gradle resolves build plugins before evaluating the app's build script.
pluginManagement {
    plugins {
        // Use one Android Gradle Plugin version for :app and Flutter's generated
        // library. Central defaults let each subproject request its plugin by ID.
        val androidGradlePluginVersion = "9.5.3"
        id("com.android.application") version androidGradlePluginVersion
        id("com.android.library") version androidGradlePluginVersion
    }
    repositories {
        google() // Publishes the Android Gradle Plugin.
        mavenCentral() // Hosts Kotlin and other JVM artifacts.
        gradlePluginPortal() // Supplies Gradle plugin markers when needed.
    }
}

// Keep app dependency repositories in one place so all modules resolve consistently.
dependencyResolutionManagement {
    // Flutter contributes repositories while configuring :flutter. Resolve app
    // dependencies from this shared list so both projects use the same sources.
    repositoriesMode.set(RepositoriesMode.PREFER_SETTINGS)

    // Flutter's engine artifacts live outside Google Maven. Honor the optional
    // SDK mirror setting when someone already uses it in their environment.
    val flutterStorageUrl = System.getenv("FLUTTER_STORAGE_BASE_URL") ?: "https://storage.googleapis.com"
    repositories {
        google() // Hosts AndroidX, including Jetpack Compose.
        mavenCentral() // Supplies Kotlin and other JVM libraries.
        maven("$flutterStorageUrl/download.flutter.io") // Supplies the Flutter Android engine artifacts.
    }
}

// The root name appears in Gradle and Android Studio. :app produces the installable APK.
rootProject.name = "AddToAppAndroidHost"
include(":app")

// The sibling module's generated settings script registers :flutter and gives
// Gradle access to Flutter's build plugin. A relative path works across machines.
val flutterInclude = settingsDir.parentFile.resolve("flutter_module/.android/include_flutter.groovy")
check(flutterInclude.isFile) {
    // The generated runner is excluded from Git, so a fresh checkout needs this step.
    "Flutter's Android files are missing. Run 'flutter pub get' in the sibling flutter_module directory."
}
apply(from = flutterInclude)
