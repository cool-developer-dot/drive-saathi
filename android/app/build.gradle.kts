import java.security.KeyStore
import java.security.cert.X509Certificate
import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Signing the store app -------------------------------------------------------
//
// android/key.properties says where the upload key is and is never in git.
// Make both with tool/create_upload_key.sh. Without them only the dev app can
// be built: the store app never falls back to the debug key.
val uploadKeyFile = rootProject.file("key.properties")
val uploadKey =
    Properties().apply {
        if (uploadKeyFile.exists()) uploadKeyFile.inputStream().use { load(it) }
    }

// CI has no upload key. This builds the store app without any signature, so
// the result can be checked but never installed or uploaded.
val unsignedStoreBuild =
    providers.gradleProperty("unsignedStoreBuild").orNull == "true"

// Firebase --------------------------------------------------------------------
//
// Each app has its own Firebase project file, which is not in git:
//   src/dev/google-services.json and src/prod/google-services.json
// Without them the app builds and works, but cannot send feedback or crash
// reports. tool/check_store_build.py --upload refuses such a store app.
if (listOf("dev", "prod").all { file("src/$it/google-services.json").exists() }) {
    apply(plugin = "com.google.gms.google-services")
    apply(plugin = "com.google.firebase.crashlytics")
    // A build sends nothing by itself. For a build that goes to Play, set
    // ORG_GRADLE_PROJECT_sendCodeNames=true: Crashlytics then gets the list
    // of shortened code names, and can show the real ones in crash reports.
    val sendCodeNames = providers.gradleProperty("sendCodeNames").isPresent
    tasks.matching { it.name.startsWith("uploadCrashlyticsMappingFile") }.configureEach {
        enabled = sendCodeNames
    }
}

// Ads -------------------------------------------------------------------------
//
// The AdMob app's number is needed here and in Dart, so it is written down
// once, in Dart. The dev app always uses Google's test number.
val testAdMobApp = "ca-app-pub-3940256099942544~3347511713"
val storeAdMobApp =
    Regex("storeApp = '(ca-app-pub-[0-9]+~[0-9]+)'")
        .find(rootProject.file("../lib/app/ad_ids.dart").readText())
        ?.groupValues
        ?.get(1)
        ?: throw GradleException("lib/app/ad_ids.dart has no AdMob app id")

android {
    namespace = "com.drivesaathi.app"
    // flutter_local_notifications 23 needs API 37 to compile against.
    compileSdk = 37
    ndkVersion = flutter.ndkVersion

    compileOptions {
        // Scheduled alerts use java.time on Android 7 too.
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // Can change freely until the first Play Console upload; permanent after.
        applicationId = "com.drivesaathi.app"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = 24
        targetSdk = 36
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildFeatures {
        resValues = true
    }

    signingConfigs {
        create("upload") {
            uploadKey.getProperty("storeFile")?.let { storeFile = file(it) }
            storePassword = uploadKey.getProperty("storePassword")
            keyAlias = uploadKey.getProperty("keyAlias")
            keyPassword = uploadKey.getProperty("keyPassword")
        }
    }

    // dev installs beside the store app and shows the component gallery.
    flavorDimensions += "env"
    productFlavors {
        create("dev") {
            dimension = "env"
            applicationIdSuffix = ".dev"
            versionNameSuffix = "-dev"
            resValue("string", "app_name", "DriveSaathi Dev")
            signingConfig = signingConfigs.getByName("debug")
            manifestPlaceholders["adMobApp"] = testAdMobApp
        }
        create("prod") {
            dimension = "env"
            resValue("string", "app_name", "DriveSaathi")
            manifestPlaceholders["adMobApp"] = storeAdMobApp
            signingConfig =
                if (unsignedStoreBuild) null else signingConfigs.getByName("upload")
        }
    }

    buildTypes {
        release {
            // Each flavour brings its own key: see productFlavors.
            signingConfig = null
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
    // The same versions as the Flutter plugins use.
    implementation(platform("com.google.firebase:firebase-bom:35.3.0"))
    implementation("com.google.firebase:firebase-common")
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}

/** Stops a store build that has no upload key, before anything is compiled. */
abstract class CheckUploadKey : DefaultTask() {
    // The password stays out of the build's inputs, reports and messages.
    @get:Internal
    val key = Properties()

    @get:Internal
    abstract val keyStoreFile: RegularFileProperty

    @TaskAction
    fun check() {
        val missing =
            listOf("storeFile", "storePassword", "keyAlias", "keyPassword")
                .filter { key.getProperty(it).isNullOrBlank() }
        if (missing.isNotEmpty()) {
            refuse("android/key.properties is missing, or has no ${missing.joinToString()}")
        }
        val file = keyStoreFile.get().asFile
        if (!file.isFile) refuse("the key file named in android/key.properties was not found")
        val alias = key.getProperty("keyAlias")
        val certificate =
            try {
                KeyStore
                    .getInstance(file, key.getProperty("storePassword").toCharArray())
                    .getCertificate(alias) as? X509Certificate
            } catch (_: Exception) {
                refuse("the key file could not be opened; check the password")
            }
        if (certificate == null) refuse("the key file has no key with the name in keyAlias")
        // By what the key says, not by its file name: a copy is refused too.
        if (certificate.subjectX500Principal.name.contains("CN=Android Debug", true)) {
            refuse("this is Android's debug key")
        }
    }

    private fun refuse(why: String): Nothing =
        throw GradleException(
            "The store app was not built: $why.\n" +
                "Create the upload key with tool/create_upload_key.sh. " +
                "The dev app needs no key: --flavor dev -t lib/main_dev.dart",
        )
}

val checkUploadKey =
    tasks.register<CheckUploadKey>("checkUploadKey") {
        key.putAll(uploadKey)
        uploadKey.getProperty("storeFile")?.let { keyStoreFile.set(file(it)) }
    }

if (!unsignedStoreBuild) {
    tasks
        .matching { it.name == "preProdReleaseBuild" }
        .configureEach { dependsOn(checkUploadKey) }
}
