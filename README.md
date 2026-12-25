# MINDTRACE — The Human Intelligence Academy

> **OBSERVE DEEPER. THINK SHARPER. BECOME BETTER.**

MINDTRACE is an original, dark cinematic Flutter mobile application for personality development and human intelligence training. Built with Material 3, Riverpod, GoRouter, local-first persistence, optional Supabase backend integration, and automated GitHub Actions Android builds.

---

## Features

- **5-Tab Navigation:** Home, Missions, AI Coach, Skills, and Journal.
- **Academy Dashboard:** Personalized greeting, rank & level, XP progress bar, daily mission spotlight, training streak, five skill indicators, mentor note, and unlocked achievements.
- **Reusable Mission Engine (12 Playable Missions):**
  - *Scene Recall* (`CustomPainter` vector scenes, countdown preview, hide-and-recall questions).
  - *Clue Deduction* (evidence cards and disciplined logical analysis).
  - *Conversation Builder* (dialogue selection + optional written response with constructive rubric feedback).
  - *Sequence Memory* (memorize and reconstruct ordered cues).
- **MINDTRACE Mentor (AI Coach):**
  - Two modes: **Personal Coach** and **Mission Generator**.
  - Works out of the box in clearly labeled **Offline Demo Mode**.
  - Provider abstraction calls a Supabase Edge Function when configured (zero private API keys in Flutter code).
- **Skills & Ranks:** Observer, Thinker, Communicator, Strategist, Self-Awareness. Ranks: *Initiate → Observer → Analyst → Strategist → Master Mind* (gamification milestones, not scientific intelligence assessments).
- **Personal Journal:** Reflections, observations, goals, confidence logs (1–5), search, local persistence, and completed mission log.
- **Onboarding & Profile:** Skippable onboarding, daily target slider, local JSON export preview, and reset local data.

---

## Screenshots

_Add screenshots here after running the app on an Android/iOS device or emulator:_

| Home Dashboard | Mission Engine | AI Coach | Skills | Journal |
| --- | --- | --- | --- | --- |
| _TBD_ | _TBD_ | _TBD_ | _TBD_ | _TBD_ |

---

## Folder Structure

```text
MINDTRACE/
├── .github/workflows/
│   ├── android-build.yml          # Automated release APK workflow
│   └── android-aab.yml            # Automated release AAB workflow
├── android/                       # Android Gradle & Manifest config
├── ios/                           # iOS Runner config (requires macOS/Xcode to build)
├── lib/
│   ├── app/                       # MaterialApp & GoRouter setup
│   ├── core/                      # Config, theme (#100B20/#211638/#8B5CF6/#00B8FF), shared widgets
│   ├── data/                      # 12 structured missions & initial sample data
│   ├── features/                  # onboarding, navigation, home, missions, ai_coach, skills, journal, profile
│   ├── models/                    # Rank, Skill, Mission, Journal, Achievement, Chat, UserProfile
│   ├── providers/                 # Riverpod StateNotifier & providers
│   ├── services/                  # LocalStorageService, SupabaseService, AiCoachProvider
│   └── main.dart
├── supabase/
│   ├── migrations/0001_initial_schema.sql
│   └── functions/mindtrace-mentor/index.ts
├── test/
│   └── mindtrace_core_test.dart
├── .env.example
├── .gitignore
├── analysis_options.yaml
├── pubspec.yaml
└── README.md
```

---

## Local Development

### Prerequisites
- Flutter stable SDK (`3.27.4` recommended to match CI)
- Dart SDK `>=3.4.0 <4.0.0`
- Java 17 (for Android builds)
- Android Studio / Android SDK (or Xcode on macOS for iOS)

### Commands

```bash
flutter pub get
dart format .
flutter analyze
flutter test
flutter run
```

To run with optional Supabase credentials:

```bash
flutter run \
  --dart-define=SUPABASE_URL=https://your-project-ref.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=your-supabase-anon-key
```

---

## Supabase Configuration (Optional)

MINDTRACE runs completely locally in **Offline Demo Mode** when Supabase credentials are omitted.

To enable cloud backend features:
1. Create a Supabase project.
2. Run `supabase/migrations/0001_initial_schema.sql` in the SQL Editor (creates tables, indexes, and owner-only RLS policies).
3. Copy `.env.example` for reference (never commit real secrets).
4. Pass `SUPABASE_URL` and `SUPABASE_ANON_KEY` via `--dart-define`.

---

## AI Provider Configuration (Optional)

Private AI API keys must **never** be placed in Flutter source code.

1. Set secrets on your Supabase project:
   ```bash
   supabase secrets set AI_API_KEY=your-provider-key AI_MODEL=gpt-4o-mini
   ```
2. Deploy the Edge Function:
   ```bash
   supabase functions deploy mindtrace-mentor
   ```

---

## GitHub Repository Setup & Automated APK Build

1. Create a new repository on GitHub (public repositories include free GitHub Actions minutes; private repositories have a monthly free-tier allowance).
2. From inside the `MINDTRACE/` directory, initialize Git and push to `main`:
   ```bash
   git init
   git add .
   git commit -m "Initial MINDTRACE academy app"
   git branch -M main
   git remote add origin https://github.com/<your-username>/<your-repo>.git
   git push -u origin main
   ```
3. GitHub Actions automatically runs:
   - `.github/workflows/android-build.yml` → builds **release APK**
   - `.github/workflows/android-aab.yml` → builds **release AAB**
4. You can also trigger either workflow manually via **Actions → Select workflow → Run workflow**.

### How to Download the APK

1. Open your GitHub repository in a browser.
2. Click the **Actions** tab.
3. Open a successful **Android Release APK Build** workflow run.
4. Scroll to **Artifacts**.
5. Download **`MINDTRACE-Android-APK`**, extract the ZIP, and install `app-release.apk` on your Android device.

---

## Android Signing (Production Release)

For initial testing, `android/app/build.gradle` falls back to Flutter's standard debug signing key when `android/key.properties` is absent. **Never commit keystores or passwords.**

To configure production signing later in GitHub Actions:
1. Generate an upload keystore locally with `keytool`.
2. Encode it as base64 and store in GitHub Secrets:
   - `ANDROID_KEYSTORE_BASE64`
   - `ANDROID_KEYSTORE_PASSWORD`
   - `ANDROID_KEY_ALIAS`
   - `ANDROID_KEY_PASSWORD`
3. Decode the keystore and write `android/key.properties` inside the workflow before running `flutter build apk --release` or `flutter build appbundle --release`.

---

## iOS Build Notes

The `ios/` directory is prepared for iOS compatibility (`Info.plist`, `AppDelegate.swift`, `.xcconfig`).
- Building or archiving an `.ipa` **requires macOS and Xcode** (plus an Apple Developer signing profile for device installation or App Store distribution).
- The Android APK/AAB GitHub Actions workflows **do not** produce an iOS app.

---

## Troubleshooting

- **`dart format` fails in CI:** Run `dart format .` locally and commit the formatted files.
- **Gradle/Java mismatch:** Ensure Java 17 is active (`java -version`).
- **APK artifact missing:** Confirm the workflow step `Build release APK` succeeded before checking **Artifacts**.
- **Supabase demo mode still shown:** Verify both `SUPABASE_URL` and `SUPABASE_ANON_KEY` were passed with `--dart-define`.
