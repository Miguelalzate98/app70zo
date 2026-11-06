import java.io.FileInputStream
import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Llave propia para firmar la app (la crea crear_llave.ps1). Vive fuera del
// proyecto y nunca se sube a GitHub. Si no está, se firma con la de prueba.
val propiedadesLlave = Properties()
val archivoLlave = rootProject.file("key.properties")
val hayLlave = archivoLlave.exists()
if (hayLlave) {
    FileInputStream(archivoLlave).use { propiedadesLlave.load(it) }
}

android {
    namespace = "com.setentazo.app70zo"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        // Necesario para los avisos programados (flutter_local_notifications).
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.setentazo.app70zo"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (hayLlave) {
            create("release") {
                keyAlias = propiedadesLlave["keyAlias"] as String
                keyPassword = propiedadesLlave["keyPassword"] as String
                storeFile = file(propiedadesLlave["storeFile"] as String)
                storePassword = propiedadesLlave["storePassword"] as String
            }
        }
    }

    buildTypes {
        release {
            // Con la llave propia si existe; si no, con la de prueba.
            signingConfig = if (hayLlave) {
                signingConfigs.getByName("release")
            } else {
                signingConfigs.getByName("debug")
            }
            // Reglas para que la versión final no rompa los avisos programados.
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

flutter {
    source = "../.."
}

dependencies {
    // Necesario para los avisos programados (flutter_local_notifications).
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}