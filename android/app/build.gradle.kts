plugins {
    id("com.android.application")
    // START: FlutterFire Configuration
    id("com.google.gms.google-services")
    // END: FlutterFire Configuration
    id("kotlin-android")
    // Flutter Gradle plugin must be applied last
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.talkntaste.app"


    compileSdk = 35

    defaultConfig {
        applicationId = "com.talkntaste.app"


        minSdk = flutter.minSdkVersion
        targetSdk = 35
        versionCode = 2
        versionName = "1.0.1"
    }

    signingConfigs {
    create("release") {
        storeFile = file("../upload-keystore.jks")
        storePassword = "talkntaste"
        keyAlias = "upload"
        keyPassword = "talkntaste"
    }
}

buildTypes {
    debug {
        signingConfig = signingConfigs.getByName("debug")
    }

    release {
        signingConfig = signingConfigs.getByName("release")
        isMinifyEnabled = false
        isShrinkResources = false
    }
}

compileOptions {
    sourceCompatibility = JavaVersion.VERSION_17
    targetCompatibility = JavaVersion.VERSION_17
}


    kotlinOptions {
        jvmTarget = "17"
    }
}


   

flutter {
    source = "../.."
}
