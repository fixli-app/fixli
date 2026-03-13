// android/app/build.gradle.kts

import java.util.Properties
import java.nio.charset.StandardCharsets

// ✅ Läs in key.properties (signering)
val keystorePropertiesFile = rootProject.file("key.properties")
val keystoreProperties = Properties()
if (keystorePropertiesFile.exists()) {
    keystorePropertiesFile.reader(StandardCharsets.UTF_8).use { reader ->
        keystoreProperties.load(reader)
    }
}

plugins {
    id("com.android.application")
    id("kotlin-android")
    id("com.google.gms.google-services")
    // Flutter plugin måste ligga sist
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "se.fixli.app"
    compileSdk = 36
    ndkVersion = "27.0.12077973"

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = "17"
    }

    signingConfigs {
        create("release") {
            if (keystorePropertiesFile.exists()) {
                storeFile = file(keystoreProperties.getProperty("storeFile"))
                storePassword = keystoreProperties.getProperty("storePassword")
                keyAlias = keystoreProperties.getProperty("keyAlias")
                keyPassword = keystoreProperties.getProperty("keyPassword")
            }
        }
    }

    defaultConfig {
        applicationId = "se.fixli.app"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("release")
            isMinifyEnabled = false
            isShrinkResources = false
        }
        debug {
            signingConfig = signingConfigs.getByName("release")
        }
    }
}

flutter {
    source = "../.."
}

dependencies {
    // ✅ Firebase BOM (för push-notiser, auth, etc.)
    implementation(platform("com.google.firebase:firebase-bom:33.1.1"))

    // ✅ Kotlin standardbibliotek
    implementation(kotlin("stdlib-jdk8"))

    // ✅ UCrop — krävs av ImageCropper för beskärning i helskärm
    implementation("com.github.yalantis:ucrop:2.2.8")

    // ✅ AppCompat & Core KTX — behövs av UCropActivity
    implementation("androidx.appcompat:appcompat:1.7.0")
    implementation("androidx.core:core-ktx:1.13.1")

    // ✅ Material Design-komponenter (för säkerhets skull)
    implementation("com.google.android.material:material:1.12.0")
}
