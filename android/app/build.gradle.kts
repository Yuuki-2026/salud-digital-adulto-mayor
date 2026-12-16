plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Google Services (Firebase) 4.4.4.
// La versión se declara en android/build.gradle.kts (nivel raíz) y aquí se
// aplica el plugin. Se aplica de forma condicional para que el kit pueda
// compilarse y ejecutarse en modo contingencia (sin Firebase) cuando el docente
// todavía no ha entregado google-services.json:
//
//   - Si existe android/app/google-services.json -> se aplica el plugin y
//     Firebase.initializeApp() usa la configuración nativa.
//   - Si no existe -> no se aplica; la app arranca y lib/firebase_bootstrap.dart
//     devuelve ResultadoFirebase(inicializado: false).
//
// Para exigir Firebase en la compilación, mueve
// id("com.google.gms.google-services") al bloque plugins {} de arriba.
if (file("google-services.json").exists()) {
    apply(plugin = "com.google.gms.google-services")
}

android {
    namespace = "pe.edu.uandina.salud_digital_epl"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // Identificador de la app del aula. Debe coincidir con package_name en
        // android/app/google-services.json (lo entrega el docente).
        applicationId = "pe.edu.uandina.salud_digital_epl"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            // TODO: Add your own signing config for the release build.
            // Signing with the debug keys for now, so `flutter run --release` works.
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

flutter {
    source = "../.."
}

kotlin {
    compilerOptions {
        jvmTarget.set(org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17)
    }
}
