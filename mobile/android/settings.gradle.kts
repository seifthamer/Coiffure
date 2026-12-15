pluginManagement {
    // add_2_calendar 3.1.1 does not compile on Gradle 8.14: java.srcDirs() is an
    // error, and kotlin {} is unresolved because the Kotlin plugin is not applied.
    val pubCacheRoot = System.getenv("PUB_CACHE")
        ?: "${System.getProperty("user.home")}/.pub-cache"
    val brokenScript = java.io.File(
        pubCacheRoot,
        "hosted/pub.dev/add_2_calendar-3.1.1/android/build.gradle.kts",
    )
    val patchedScript = java.io.File(
        settings.settingsDir,
        "patches/add_2_calendar.build.gradle.kts",
    )
    if (
        brokenScript.isFile &&
        patchedScript.isFile &&
        brokenScript.readText().contains("java.srcDirs(")
    ) {
        brokenScript.writeText(patchedScript.readText())
    }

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
    id("com.google.gms.google-services") version "4.4.2" apply false
}

include(":app")
