# SafeSewer Cleaner App (Flutter)

Very simple phone app for sanitation workers. Big icons, colours + icons + words,
voice in English / Hindi / Marathi.

**Status (11 Dec 2026):** built and runs with MOCK data. Not yet connected to the real
backend. Not tested on a real Android phone yet. Hindi and Marathi text were
machine-written: a native speaker must check them.

## Design (v2)
Figma: https://www.figma.com/design/paaMkhXyMoVIfoBAy1aTnJ (login, PIN, home, alert, tasks, SOS).
Font: Mukta (Latin + Devanagari), bundled in assets/fonts. Colours in lib/theme.dart.

## Login
Mobile number + 4-digit PIN. Demo (mock mode): 98765 43210, PIN 1234.
Real backend: POST /api/v1/auth/login {phone, pin} -> {token, worker}. Token sent as Bearer.
Log out from the "Me" tab.

## What it does
- Home: each manhole shows RED (danger) / AMBER (warning) / GREEN (no sensor alert) / GREY (no data).
  GREEN always says "This is NOT permission to enter". The app never says "safe".
- New danger/warning alert: full red/amber screen, vibration, phone notification and voice
  ("Listen" repeats it). "I understand" acknowledges it, but the manhole stays red until the
  backend closes the alert.
- Every alert ends with: "Do not enter. Follow your supervisor and use a certified gas detector."
- My tasks: Accept -> scan QR at the manhole (check-in) -> Work finished.
  Check-in only records arrival, it never means entry is allowed.
- Safety rules: 6 picture rules, can be read aloud.
- EMERGENCY: hold the red button 1.5 s. Sends to server (server SMSes supervisor), and always
  shows "Call supervisor" and "SMS supervisor" buttons that work without internet.
- Shows "SIMULATED DATA" tag for simulated nodes.
- Demo controls (mock mode only): long-press "Namaste, Ramesh" on Home to trigger
  gas danger, blockage, water warning, sensor offline, or normal.

## Run it
1. Install Flutter (3.50 or newer) and Android Studio. Check with `flutter doctor`.
2. In this folder: `flutter pub get`
3. Phone: enable USB debugging, plug in, then `flutter run`
   Or in Chrome: `flutter run -d chrome` (no vibration/notifications in the browser).
4. Make an APK to share: `flutter build apk --release` -> `build/app/outputs/flutter-apk/app-release.apk`

## Connect to the real backend
Live demo backend (Render, free tier):
`flutter run -d chrome --dart-define=API_BASE_URL=https://safesewer-backend-one8.onrender.com/api/v1`
It sleeps after 15 min idle; the first request then takes about 1 minute. The app waits up to 60 s and shows "Waking the server" on login.
Local backend: `flutter run --dart-define=API_BASE_URL=http://<laptop-ip>:8000/api/v1`
Without it the app uses the built-in mock data (`lib/api.dart`, class MockApi).
Uses data contract v0.3 (`/mnt/project-files/contracts/data-contract-v0.1.md`). Backend: github.com/sewersafey-cyber/safesewer-backend. Manhole status no_alert/warning/danger/offline is shown as green/amber/red/grey.

## QR codes
`qr/MH-PN-001.png` and `qr/MH-PN-002.png` hold `SAFESEWER:MH-PN-001` / `...002`. Print and stick on the drums.

## Voice
Uses the phone's text-to-speech. If Marathi or Hindi is silent, install the voice:
Android Settings > Accessibility/System > Text-to-speech > Google > Install voice data > Marathi / Hindi.

## Files
- `lib/main.dart` app start, alert overlay on top of every screen
- `lib/app_state.dart` polling every 5 s, new-alert detection, actions
- `lib/api.dart` real API + mock API
- `lib/i18n.dart` all words in 3 languages, safety rules
- `lib/phone.dart` voice, vibration, notifications, GPS, call/SMS
- `lib/screens/` home, manhole, alerts, tasks, QR scan, safety, emergency
- `test/widget_test.dart` QR parsing, status colours, "never safe" checks

## Not done yet
- Real push via Firebase (optional for demo; app polls every 5 s and shows phone notifications while open)
- Real backend connection test, real phone test, native-speaker check of translations
