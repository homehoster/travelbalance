plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.github.homehoster.travelbalance"
    compileSdk = 37 // flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.github.homehoster.travelbalance"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // Version kommt aus pubspec.yaml (version: x.y.z+build)
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    // Keine Signatur im Gradle-Skript: Release-APKs werden extern signiert
    // F-Droid signiert selbst.
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}