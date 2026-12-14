# Super Barber

Flutter app for clients, barbers, and the admin. French by default, Arabic in RTL.

## Run

Start the API first (`backend/README.md`), then:

```bash
cd mobile
flutter pub get
flutter run
```

The app talks to `http://127.0.0.1:4000` on the iOS simulator and desktop, and to `http://10.0.2.2:4000` on the Android emulator. A phone on the same Wi-Fi needs your computer's LAN address:

```bash
flutter run --dart-define=API_URL=http://192.168.1.20:4000
```

## Checks

```bash
flutter analyze
flutter test
dart format .
```

## Release builds

```bash
flutter build apk --release --dart-define=API_URL=https://api.example.com
flutter build appbundle --release --dart-define=API_URL=https://api.example.com
```

### Android signing

1. Create a keystore (once) and keep it outside git:

```bash
keytool -genkey -v -keystore upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

2. Create `android/key.properties` (gitignored) with `storePassword`, `keyPassword`, `keyAlias`, and `storeFile`.
3. Point `android/app/build.gradle.kts` `release` `signingConfig` at that keystore.
4. Build the app bundle with the command above and upload it to Play Console.

The debug build still signs with the debug key so `flutter run --release` works before that file exists.

Application id: `com.superbarber.app`. Display name: Super Barber.

## Manual QA

1. Two clients book the same slot. The second sees the taken-slot message and returns to the refreshed time step.
2. A pending employee can sign in only as far as the pending screen. After approval, the same password opens Aujourd'hui.
3. A day off removes that barber's slots for the date.
4. A client cannot cancel inside the last 3 hours. The button stays disabled with the explanation.
5. Arabic switches the whole app to RTL, including the booking stepper and both bottom bars.
6. A tablet width keeps the content centered at 560.
7. Dark mode keeps bone, brass, moss, and clay readable.
8. Leave the app open past the access-token lifetime, then pull to refresh. The session refreshes without a new login.
9. Turn the network off. Lists show the network message and retry, not a raw error.
10. An admin opens a booking, assigns another barber on a free slot, and the previous barber no longer sees it as confirmed.
