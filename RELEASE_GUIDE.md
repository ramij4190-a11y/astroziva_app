# AstroZiva Native App — Play Store & App Store Release Guide

## 1. Prerequisites
1. Install **Flutter SDK** (`https://docs.flutter.dev/get-started/install`) and add `flutter/bin` to your Windows `PATH`.
2. Run inside `astroziva_app/`:
   ```bash
   flutter pub get
   flutter analyze
   ```

## 2. Firebase & Meta App Setup
- **Firebase (FCM Push):** Place `google-services.json` in `android/app/` and `GoogleService-Info.plist` in `ios/Runner/`.
- **Meta App Events:** Add your `facebook_app_id` and `facebook_client_token` to `android/app/src/main/res/values/strings.xml` and `ios/Runner/Info.plist`.
- **Razorpay:** Replace `YOUR_RAZORPAY_KEY_ID` in `lib/features/wallet/wallet_screen.dart` with your live Razorpay Key ID.

## 3. Build Release Android App Bundle (`.aab`)
```bash
flutter build appbundle --release
```
Output: `build/app/outputs/bundle/release/app-release.aab` (ready to upload to Google Play Console).

## 4. Build Release iOS Archive (`.ipa`)
On macOS with Xcode:
```bash
flutter build ipa --release
```
Output: `build/ios/ipa/astroziva_app.ipa` (ready to upload via Transporter / Xcode Organizer to App Store Connect).
