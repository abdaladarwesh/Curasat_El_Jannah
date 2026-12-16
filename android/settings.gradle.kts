pluginManagement {
    val flutterSdkPath =
        run {
            val properties = java.util.Properties()
            file("local.properties").inputStream().use { properties.load(it) }
            val flutterSdkPath = properties.getProperty("flutter.sdk")
            require(flutterSdkPath != null) { "flutter.sdk not set in local.properties" }
            flutterSdkPath
        }

    includeBuild("$flutterSdkPath/packages/flutter_tools/gradle")

    repositories {
        google()
        mavenCentral()
        gradlePluginPortal()
    }
}

plugins {
    id("dev.flutter.flutter-plugin-loader") version "1.0.0"
    id("com.android.application") version "8.11.1" apply false
    id("org.jetbrains.kotlin.android") version "2.2.20" apply false
}

// The ffmpeg_kit_flutter_new plugin depends on ffmpeg-kit-full-gpl, which
// carries 42 MB of native code per ABI. The app only concatenates mp3 files,
// so swap in the audio build (19.6 MB per ABI, same Java API) for every
// project, including the plugin's own.
gradle.beforeProject {
    configurations.all {
        resolutionStrategy.dependencySubstitution {
            substitute(module("com.antonkarpenko:ffmpeg-kit-full-gpl"))
                .using(module("com.antonkarpenko:ffmpeg-kit-audio:2.2.1"))
        }
    }
}

include(":app")
