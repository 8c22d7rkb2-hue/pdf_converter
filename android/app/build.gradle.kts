import java.io.File
import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
fun resolveKeystoreFile(rawPath: String?): File? {
    val cleaned = rawPath?.trim().orEmpty()
    if (cleaned.isEmpty()) return null
    val direct = File(cleaned)
    if (direct.isAbsolute) return direct
    val appRelative = file(cleaned)
    if (appRelative.exists()) return appRelative
    return rootProject.file(cleaned)
}

val resolvedKeystoreFile: File? = if (keystorePropertiesFile.exists()) {
    keystorePropertiesFile.reader(Charsets.UTF_8).use { reader ->
        val cleanText = reader.readText().removePrefix("\uFEFF")
        keystoreProperties.load(cleanText.reader())
    }
    resolveKeystoreFile(keystoreProperties.getProperty("storeFile"))?.takeIf { it.exists() }
} else {
    null
}
val hasReleaseKeystore: Boolean = resolvedKeystoreFile != null

android {
    namespace = "com.scanbinder.pdfconverter"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.scanbinder.pdfconverter"
        minSdk = 24
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        val admobAndroidAppId = System.getenv("ADMOB_ANDROID_APP_ID")
            ?.takeIf { it.isNotBlank() }
            ?: "ca-app-pub-7700041399481940~9124067464"
        manifestPlaceholders["admobAppId"] = admobAndroidAppId
    }

    signingConfigs {
        if (hasReleaseKeystore) {
            create("release") {
                keyAlias = keystoreProperties.getProperty("keyAlias")?.trim()
                keyPassword = keystoreProperties.getProperty("keyPassword")?.trim()
                storeFile = resolvedKeystoreFile
                storePassword = keystoreProperties.getProperty("storePassword")?.trim()
            }
        }
    }

    buildTypes {
        release {
            vcsInfo.include = false
            signingConfig = if (hasReleaseKeystore) {
                signingConfigs.getByName("release")
            } else {
                signingConfigs.getByName("debug")
            }
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro",
            )
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

dependencies {
    implementation("com.tom-roush:pdfbox-android:2.0.27.0")
    implementation("com.google.android.gms:play-services-mlkit-document-scanner:16.0.0-beta1")
    implementation("org.jetbrains.kotlinx:kotlinx-coroutines-android:1.8.1")
}

flutter {
    source = "../.."
}
