plugins {
    id("com.android.application") version "8.11.1"
    id("org.jetbrains.kotlin.android") version "2.2.21" apply false
}

val seedDir = providers.gradleProperty("seedDir")
val signingEnv = listOf("QM_ANDROID_KEYSTORE", "QM_ANDROID_STORE_PASSWORD",
    "QM_ANDROID_KEY_ALIAS", "QM_ANDROID_KEY_PASSWORD").associateWith(System::getenv)

android {
    namespace = "org.kotopedia.quiz.shell"
    compileSdk = 36
    defaultConfig {
        applicationId = "org.kotopedia.quiz.shell"
        minSdk = 26
        targetSdk = 36
        versionCode = providers.gradleProperty("androidVersionCode").map(String::toInt).getOrElse(1)
        versionName = "1.0.0"
    }
    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }
    buildFeatures {
        buildConfig = true
    }
    buildTypes.getByName("debug") {
        applicationIdSuffix = ".debug"
        resValue("string", "app_name", "Квизипедия (тест)")
    }
    if (signingEnv.values.all { !it.isNullOrBlank() }) {
        signingConfigs.create("publication") {
            storeFile = rootProject.file(signingEnv.getValue("QM_ANDROID_KEYSTORE")!!)
            storePassword = signingEnv.getValue("QM_ANDROID_STORE_PASSWORD")
            keyAlias = signingEnv.getValue("QM_ANDROID_KEY_ALIAS")
            keyPassword = signingEnv.getValue("QM_ANDROID_KEY_PASSWORD")
        }
        buildTypes.getByName("release").signingConfig = signingConfigs.getByName("publication")
    }
    seedDir.orNull?.let { sourceSets.getByName("main").assets.srcDir(rootProject.file(it)) }
}

dependencies {
    testImplementation("junit:junit:4.13.2")
    testImplementation("org.json:json:20240303")
}

tasks.configureEach {
    if (name == "mergeDebugAssets" || name == "mergeReleaseAssets") {
        doFirst {
            val directory = seedDir.orNull?.let(rootProject::file)
            check(directory != null && directory.resolve("web/bundle-manifest.json").isFile) {
                "Prepare the seed with bundle.py, then pass -PseedDir=<parent of web/>."
            }
            if (name == "mergeReleaseAssets") {
                check(signingEnv.values.all { !it.isNullOrBlank() }) {
                    "Set the Quiz Master signing environment to build a release APK."
                }
            }
        }
    }
}
