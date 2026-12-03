import java.util.Properties
import java.io.FileInputStream

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

val secretsProperties = Properties().apply {
    val secretsFile = rootProject.file("secrets.properties")
    if (secretsFile.exists()) {
        load(FileInputStream(secretsFile))
    }
}
val metaApplicationId =
    secretsProperties.getProperty("META_APPLICATION_ID") ?: "YOUR_APP_ID"
val metaClientToken =
    secretsProperties.getProperty("META_CLIENT_TOKEN") ?: "YOUR_CLIENT_TOKEN"

android {
    namespace = "io.rodcone.flutter_meta_wearables_dat_example"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "io.rodcone.flutter_meta_wearables_dat_example"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = 29
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        manifestPlaceholders["META_APPLICATION_ID"] = metaApplicationId
        manifestPlaceholders["META_CLIENT_TOKEN"] = metaClientToken
    }

    lint {
        // lintVitalRelease cannot resolve FlutterFragmentActivity on its
        // classpath and reports MainActivity as not instantiatable, failing
        // the release build. Known false positive with the Flutter Gradle
        // plugin; the activity hierarchy is exercised at runtime regardless.
        disable += "Instantiatable"
    }

    buildTypes {
        release {
            // TODO: Add your own signing config for the release build.
            // Signing with the debug keys for now, so `flutter run --release` works.
            signingConfig = signingConfigs.getByName("debug")
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_11
    }
}

flutter {
    source = "../.."
}

// The example normalizes DAT photo orientation before sharing; core capture stays lossless.
dependencies {
    implementation("androidx.exifinterface:exifinterface:1.4.1")
    testImplementation("junit:junit:4.13.2")
    testImplementation("org.robolectric:robolectric:4.16.1")
}
