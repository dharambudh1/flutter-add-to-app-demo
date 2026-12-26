// Gradle resolves build plugins before evaluating the app's build script.
pluginManagement {
    repositories {
        google() // Publishes the Android Gradle Plugin.
        mavenCentral() // Hosts Kotlin and other JVM artifacts.
        gradlePluginPortal() // Supplies Gradle plugin markers when needed.
    }
}

// Keep app dependency repositories in one place so all modules resolve consistently.
dependencyResolutionManagement {
    repositories {
        google() // Hosts AndroidX, including Jetpack Compose.
        mavenCentral() // Supplies Kotlin and other JVM libraries.
    }
}

// The root name appears in Gradle and Android Studio. :app produces the installable APK.
rootProject.name = "AddToAppAndroidHost"
include(":app")
