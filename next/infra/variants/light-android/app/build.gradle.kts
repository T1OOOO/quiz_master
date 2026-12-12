plugins {
    id("com.android.application")
}

android {
    namespace = "org.kotopedia.quiz.light"
    compileSdk = 36

    defaultConfig {
        applicationId = "org.kotopedia.quiz.light"
        minSdk = 24
        targetSdk = 36
        versionCode = 1
        versionName = "0.1.0"
    }

    buildTypes {
        release {
            // This repository has no release signing key. The debug signature
            // makes a testable artifact only and is rejected for publication.
            signingConfig = signingConfigs.getByName("debug")
            isMinifyEnabled = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro",
            )
        }
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }
}

dependencies {
    implementation("androidx.activity:activity-ktx:1.10.1")
}
