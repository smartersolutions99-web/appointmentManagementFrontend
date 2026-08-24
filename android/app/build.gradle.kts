plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.salon_management"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        // Potrebno za flutter_local_notifications (zakazane notifikacije koriste
        // novije Java time API-je koji se „desugaruju" za starije Androide).
        isCoreLibraryDesugaringEnabled = true
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.example.salon_management"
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

    // ========================================================================
    //  FLAVORI (varijante iste aplikacije): "prod" (produkcija) i "dev" (test).
    // ------------------------------------------------------------------------
    //  - prod: zadržava originalni applicationId i ime → prava aplikacija.
    //  - dev : dobija sufiks ".dev" na applicationId → instalira se PORED
    //          produkcije (Android ih vidi kao dvije različite aplikacije),
    //          i drugačije ime "BarberSS TEST" ispod ikone.
    //
    //  Uz flavor se OBAVEZNO šalje i backend okruženje preko --dart-define:
    //     prod:  flutter build apk --release --flavor prod --dart-define=APP_ENV=prod
    //     dev :  flutter build apk --release --flavor dev  --dart-define=APP_ENV=dev
    //
    //  (Ime app-a se čita iz manifesta preko ${appName} — vidi AndroidManifest.xml.)
    // ========================================================================
    flavorDimensions += "okruzenje"
    productFlavors {
        create("prod") {
            dimension = "okruzenje"
            manifestPlaceholders["appName"] = "BarberSS"
        }
        create("dev") {
            dimension = "okruzenje"
            applicationIdSuffix = ".dev"
            // NAPOMENA: NE dodajemo versionNameSuffix ("-dev") — provjera
            // nadogradnje poredi verzije kao brojeve ("1.8.6"), pa bi je sufiks
            // pokvario. Test se ionako prepoznaje po imenu i crvenoj TEST traci.
            manifestPlaceholders["appName"] = "BarberSS TEST"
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
    // Biblioteka za „desugaring" (uz isCoreLibraryDesugaringEnabled iznad).
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}
