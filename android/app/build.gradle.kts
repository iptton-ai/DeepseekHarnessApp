import com.android.build.gradle.internal.api.ApkVariantOutputImpl

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}


android {
    namespace = "io.github.iptton.dshapp"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    defaultConfig {
        applicationId = "io.github.iptton.dshapp"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            // 发布签名由 ~/.gradle/init.d/auto-signing.gradle 统一注入
            // (globalRelease,跨应用同一身份);无该脚本的环境回退 debug。
            signingConfig = signingConfigs.getByName("debug")
        }
    }

    // F-Droid ABI split:每个 ABI 的 APK 用独立 versionCode
    // (10 * 基础码 + ABI 码,v7a=1 < arm64=2 < x86_64=3),
    // 审核要求的版本码方案,见 fdroiddata MR !47495。
    applicationVariants.configureEach {
        val variant = this
        variant.outputs.forEach { output ->
            val abiVersionCode = mapOf("armeabi-v7a" to 1, "arm64-v8a" to 2, "x86_64" to 3)[
                output.filters.find { it.filterType == "ABI" }?.identifier
            ]
            if (abiVersionCode != null) {
                (output as ApkVariantOutputImpl).versionCodeOverride =
                    variant.versionCode * 10 + abiVersionCode
            }
        }
    }
}

flutter {
    source = "../.."
}
