# AstroZiva Native App — Security, Play Store Compliance & Release Guide

## 1. Android Security & Play Store Policy Hardening Applied
- **Unique Package / Application ID:** `com.astroziva.app` (replaced banned `com.example.*` template ID).
- **Android API Compliance:** `minSdkVersion = 23` (Android 6.0+), `targetSdkVersion = 35` & `compileSdk >= 35` (Android 15 Play Store requirement).
- **Transport Security (HTTPS Only):** `usesCleartextTraffic="false"` and `res/xml/network_security_config.xml` block unencrypted HTTP traffic at OS level; API client points strictly to `https://www.astroziva.com/api`.
- **Minimal Permissions & Zero Ad-ID Tracking:** Only `INTERNET` and `ACCESS_NETWORK_STATE` declared; `com.google.android.gms.permission.AD_ID` explicitly stripped (`tools:node="remove"`).
- **Backup & Secret Protection:** `allowBackup="false"`, `fullBackupContent="false"`, `data_extraction_rules.xml` prevent ADB/cloud extraction of Android Keystore / `EncryptedSharedPreferences`.
- **Code Obfuscation:** R8 code shrinking (`isMinifyEnabled = true`), resource shrinking (`isShrinkResources = true`), and `proguard-rules.pro` enabled for release builds.
- **Play Policy Completeness:** In-app access to Privacy Policy, Terms & Conditions, Refund Policy, Astrology Disclaimer, and one-tap local session/data deletion inside the Account & Privacy screen.

## 2. Automated Cloud APK Build (GitHub Actions + Releases)
Every push to `main` triggers `.github/workflows/build-apk.yml`, runs `flutter test`, compiles a release Android APK, and publishes `AstroZiva-v1.0.0.apk` under GitHub Releases (`releases/latest`) for 1-tap mobile download.

## 3. Signing with Your Play Store Upload Keystore (`.aab`)
1. Generate a release keystore locally (keep private, never commit `.jks` or `key.properties`):
   ```bash
   keytool -genkey -v -keystore android/astroziva-upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias astroziva
   ```
2. Create `android/key.properties` (already gitignored):
   ```properties
   storePassword=YOUR_STORE_PASSWORD
   keyPassword=YOUR_KEY_PASSWORD
   keyAlias=astroziva
   storeFile=astroziva-upload.jks
   ```
3. Build Play Store bundle:
   ```bash
   flutter build appbundle --release
   ```
   Output: `build/app/outputs/bundle/release/app-release.aab`
