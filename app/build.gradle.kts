import java.util.Properties

plugins {
    id("com.android.application")
}

// 有 keystore.properties 才启用正式签名（本地自己出包 / CI 注入密钥时）；
// 没有就保持 Android 默认的 debug 签名，方便任何人 clone 下来直接构建。
// keystore.properties 与 *.jks 都在 .gitignore 里，不会进版本库。
val keystorePropsFile = rootProject.file("keystore.properties")
val keystoreProps = Properties().apply {
    if (keystorePropsFile.exists()) {
        keystorePropsFile.inputStream().use { load(it) }
    }
}

android {
    namespace = "com.jingye.focus"
    compileSdk = 35

    defaultConfig {
        applicationId = "com.jingye.focus"
        minSdk = 29
        targetSdk = 34
        versionCode = 3
        versionName = "1.1.1"
    }

    signingConfigs {
        if (keystorePropsFile.exists()) {
            create("release") {
                storeFile = file(keystoreProps.getProperty("storeFile"))
                storePassword = keystoreProps.getProperty("storePassword")
                keyAlias = keystoreProps.getProperty("keyAlias")
                keyPassword = keystoreProps.getProperty("keyPassword")
            }
        }
    }

    buildTypes {
        release {
            isMinifyEnabled = false
            proguardFiles(getDefaultProguardFile("proguard-android-optimize.txt"), "proguard-rules.pro")
            if (keystorePropsFile.exists()) {
                // 同一把 keystore 才能覆盖升级旧版本，见 README「签名」一节
                signingConfig = signingConfigs.getByName("release")
            }
        }
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }
}
