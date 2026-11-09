plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

import java.util.Properties

val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(keystorePropertiesFile.inputStream())
}

android {
    namespace = "com.osmyildiz.digitalminaret"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    // MediaPipe maps its .tflite models straight from the APK.
    androidResources {
        noCompress += "tflite"
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.osmyildiz.digitalminaret"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        create("release") {
            val storeFilePath = keystoreProperties["storeFile"] as String?
            if (!storeFilePath.isNullOrBlank()) {
                storeFile = file(storeFilePath)
            }
            storePassword = keystoreProperties["storePassword"] as String?
            keyAlias = keystoreProperties["keyAlias"] as String?
            keyPassword = keystoreProperties["keyPassword"] as String?
        }
    }

    buildTypes {
        release {
            signingConfig = if (keystorePropertiesFile.exists()) {
                signingConfigs.getByName("release")
            } else {
                signingConfigs.getByName("debug")
            }
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro",
            )
        }
    }
}

// home_widget 0.9.0 pulls androidx.glance:glance-appwidget:1.+ which now
// resolves to 1.3.0-alpha01. That alpha requires AGP 9.1+ and compileSdk
// 37; we're on AGP 8.7.3. Pin glance to the latest stable 1.1.x that
// builds cleanly here. Doing the same for the related compose-remote
// transitive (older glance didn't pull it; forcing an unused stable
// keeps any stray resolution well below alpha territory).
configurations.all {
    resolutionStrategy {
        force("androidx.glance:glance-appwidget:1.1.1")
        force("androidx.glance:glance:1.1.1")
    }
}

flutter {
    source = "../.."
}


dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
    // Sink alarm mission: on-device photo embeddings and water-sound
    // classification (0.10.35, April 2026; its native lib is 16 KB
    // page-aligned, checked 2026-11-09).
    implementation("com.google.mediapipe:tasks-vision:0.10.35")
    implementation("com.google.mediapipe:tasks-audio:0.10.35")
    implementation("androidx.core:core:1.13.1")
    // Wear OS Data Layer — used to push prayer-time snapshots from the
    // phone to the paired watch. No-op when no watch is paired.
    implementation("com.google.android.gms:play-services-wearable:18.2.0")
    // Coroutines for off-main Wear push.
    implementation("org.jetbrains.kotlinx:kotlinx-coroutines-android:1.8.1")
}
