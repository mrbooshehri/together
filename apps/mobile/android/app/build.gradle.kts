import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

val sqlcipherGenerated = layout.buildDirectory.dir("generated/sqlcipher")
android.sourceSets.getByName("main").apply {
    jniLibs.srcDir(sqlcipherGenerated.get().dir("jniLibs").asFile)
    assets.srcDir(sqlcipherGenerated.get().dir("assets").asFile)
}

val buildVerifiedSqlCipher by tasks.registering(Exec::class) {
    val buildScript = rootProject.file("../../../tools/android/build_sqlcipher_android.sh")
    inputs.file(buildScript)
    outputs.dir(sqlcipherGenerated)
    outputs.upToDateWhen { false }

    doFirst {
        val sourceInputs = providers.environmentVariable("TOGETHER_SQLCIPHER_INPUTS_DIR").orNull
            ?.takeIf { it.isNotBlank() }
            ?: throw GradleException(
                "SQLCipher source inputs are required. Set TOGETHER_SQLCIPHER_INPUTS_DIR " +
                    "to the folder containing the signature-verified source archives and public keys."
            )

        val sdkProperties = Properties().apply {
            rootProject.file("local.properties").inputStream().use { stream -> load(stream) }
        }
        val sdkDirectory = sdkProperties.getProperty("sdk.dir")
            ?: throw GradleException("Android SDK location is missing from local.properties.")
        val ndkRoot = providers.environmentVariable("ANDROID_NDK_ROOT").orNull
            ?.takeIf { it.isNotBlank() }
            ?: file("$sdkDirectory/ndk/28.2.13676358").absolutePath

        environment("TOGETHER_SQLCIPHER_INPUTS_DIR", sourceInputs)
        environment("ANDROID_NDK_ROOT", ndkRoot)
        commandLine("bash", buildScript.absolutePath, sqlcipherGenerated.get().asFile.absolutePath)
    }
}

tasks.configureEach {
    if ((name.startsWith("merge") && name.endsWith("NativeLibs")) ||
        (name.startsWith("merge") && name.endsWith("JniLibFolders")) ||
        (name.startsWith("merge") && name.endsWith("Assets"))
    ) {
        dependsOn(buildVerifiedSqlCipher)
    }
}

android {
    namespace = "dev.together.together"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "dev.together.together"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        testInstrumentationRunner = "androidx.test.runner.AndroidJUnitRunner"
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    flavorDimensions += "verification"
    productFlavors {
        create("together") {
            dimension = "verification"
        }
        create("syntheticNotificationTest") {
            dimension = "verification"
            applicationIdSuffix = ".syntheticnotificationtest"
        }
    }

    buildTypes {
        release {
            // TODO: Add your own signing config for the release build.
            // Signing with the debug keys for now, so `flutter run --release` works.
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

dependencies {
    implementation("androidx.biometric:biometric:1.1.0")
    testImplementation("junit:junit:4.12")
    androidTestImplementation("androidx.test:runner:1.3.0")
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}
