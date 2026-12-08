import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// The release signing key, kept out of the repository. See
// docs/owner-tasks.md ("signing key"). Without key.properties a release
// build is signed with the debug key and must not be published.
val keyProperties = Properties().apply {
    val file = rootProject.file("key.properties")
    if (file.exists()) file.inputStream().use { load(it) }
}

// "Dial only": no permission to place calls or read SIMs. Set
// DIAL_ONLY=true in the environment, or pass -PdialOnly=true.
val dialOnly = (System.getenv("DIAL_ONLY") ?: findProperty("dialOnly")?.toString())
    ?.equals("true", ignoreCase = true) == true

android {
    namespace = "com.example.voice_dialer"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // OWNER: replace with your own application id before the first
        // upload (it can never change afterwards), e.g. "app.nidaa.dialer".
        applicationId = "com.example.voice_dialer"
        // Android 8.0: TelecomManager.placeCall and the SIM list.
        minSdk = maxOf(26, flutter.minSdkVersion)
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (keyProperties.isNotEmpty()) {
            create("release") {
                keyAlias = keyProperties["keyAlias"] as String
                keyPassword = keyProperties["keyPassword"] as String
                storeFile = file(keyProperties["storeFile"] as String)
                storePassword = keyProperties["storePassword"] as String
            }
        }
    }

    buildTypes {
        release {
            signingConfig = if (keyProperties.isNotEmpty()) {
                signingConfigs.getByName("release")
            } else {
                signingConfigs.getByName("debug")
            }
        }
    }
}

androidComponents {
    onVariants { variant ->
        if (dialOnly) {
            variant.sources.manifests.addStaticManifestFile("src/dialOnly/AndroidManifest.xml")
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}
