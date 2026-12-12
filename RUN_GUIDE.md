# Running SOS Guardian — First Time & Every Time

App folder: `sos_app` (Flutter) · Backend: Supabase · Target: Android phone/emulator on Windows

> **Two golden rules**
> 1. Every command below must be run **inside the `sos_app` folder**.
> 2. This app reads config from **`--dart-define`**, *not* from a `.env` file. (The old README says `.env` — that is wrong; there is no `flutter_dotenv` in the project.)

---

## Part 0 — What you need

| Requirement | Notes |
|---|---|
| Flutter SDK 3.19+ | Add `flutter\bin` to PATH |
| Android Studio | For the Android SDK + emulator |
| A physical Android phone (**recommended**) | GPS + background location behave better than on emulators |
| Supabase account (free) | Backend, auth, realtime |
| Google Maps API key | Optional for first run; only needed to see the map |

---

# PART A — FIRST TIME SETUP (do once, ~20–30 min)

## A1. Install Flutter and put it on PATH

1. Download Flutter: <https://docs.flutter.dev/get-started/install/windows>
2. Extract to e.g. `C:\src\flutter` (avoid `Program Files` and paths with spaces).
3. Add `C:\src\flutter\bin` to **User → Environment Variables → Path**.
4. **Close and reopen** PowerShell, then:

```powershell
flutter --version
flutter doctor
flutter doctor --android-licenses   # press y for each prompt
```

Fix anything `flutter doctor` marks with a red ✗ before continuing.

> If `flutter` is still "not recognized", the PATH entry is wrong or the terminal was not restarted.

## A2. Repair the missing Android/iOS project files (one time)

This repo only contains a *partial* `android/` and `ios/` folder (no `MainActivity`, no Gradle files, no `ios/Runner.xcodeproj`), so `flutter run` **will fail** until Flutter regenerates them.

Run this from the `sos_app` folder. It backs up the custom files, regenerates the platform scaffolding, then restores the custom files:

```powershell
cd "C:\Users\Atharv\OneDrive\Desktop\Hack Ignite\sos_app"

# 1. Back up files we customised (permissions, Maps key, iOS settings)
Copy-Item android\app\src\main\AndroidManifest.xml "$env:TEMP\SOS_AndroidManifest.xml"
Copy-Item ios\Runner\Info.plist                        "$env:TEMP\SOS_Info.plist"
Copy-Item pubspec.yaml                                 "$env:TEMP\SOS_pubspec.yaml"

# 2. Regenerate the missing android/ and ios/ scaffolding
flutter create --platforms=android,ios --org com.hackignite --project-name sos_app .

# 3. Restore our custom files over the generated ones
Copy-Item "$env:TEMP\SOS_AndroidManifest.xml" android\app\src\main\AndroidManifest.xml -Force
Copy-Item "$env:TEMP\SOS_Info.plist"          ios\Runner\Info.plist -Force
Copy-Item "$env:TEMP\SOS_pubspec.yaml"        pubspec.yaml -Force
```

Then check that `android\app\src\main\AndroidManifest.xml` still contains the SOS permissions, the background service, and `com.google.android.geo.API_KEY`. If `flutter create` changed anything else you care about, review with:

```powershell
git status
git diff
```

## A3. Create the asset folders the app expects

`pubspec.yaml` lists three asset folders, but `assets/animations/` does not exist and the other two are empty. Flutter refuses to build in that state.

```powershell
New-Item -ItemType Directory -Force assets\images, assets\icons, assets\animations | Out-Null
"placeholder" | Set-Content assets\images\.gitkeep
"placeholder" | Set-Content assets\icons\.gitkeep
"placeholder" | Set-Content assets\animations\.gitkeep
```

## A4. Install Dart packages

```powershell
flutter pub get
```

## A5. Create the Supabase backend

1. Go to <https://supabase.com> → **New project**. Save the database password. Pick the region closest to you (e.g. Mumbai / Singapore).
2. Open **SQL Editor → New query**, paste the entire contents of
   `supabase/migrations/20241212000000_initial_schema.sql`, and click **Run**. It creates 7 tables + RLS policies.
3. **Enable Realtime** for the live updates (the migration does not do this):
   ```sql
   ALTER PUBLICATION supabase_realtime ADD TABLE
     public.sos_alerts,
     public.sos_locations,
     public.sos_responders,
     public.incidents,
     public.incident_users;
   ```
   (Or use **Database → Replication** and toggle those tables on.)
4. **Authentication → Providers → Phone**: enable it.
   - For a hackathon demo **without paying for SMS**, turn **“Confirm phone” OFF** under Authentication → Providers → Phone. Email/password-style sign-up with a phone number then works immediately, and the OTP screen is skipped.
   - If you leave confirmation ON, Supabase needs an SMS provider (Twilio, etc.). Without one, registration fails.
5. Go to **Project Settings → API** and copy:
   - **Project URL** (looks like `https://abcdefgh.supabase.co`)
   - **anon / public** key (a long `eyJ...` string)
   - ⚠️ Never use the `service_role` key in the app.

## A6. Put the keys in one file

Create `sos_app/dart_defines.json`:

```json
{
  "SUPABASE_URL": "https://YOUR-PROJECT.supabase.co",
  "SUPABASE_ANON_KEY": "YOUR-ANON-PUBLIC-KEY"
}
```

Then make sure it is never committed (the repo's `.gitignore` does **not** ignore it yet):

```powershell
Add-Content .gitignore "`ndart_defines.json"
```

> If these values are missing, the app crashes on launch with an invalid-URL/Supabase init error. They are compiled in at build time, so after editing the file you must stop and re-run the app (hot reload is not enough).

## A7. (Optional) Add a Google Maps key

Even without this, the SOS flow works — the map just renders blank.

1. <https://console.cloud.google.com> → create/select project → **APIs & Services → Library** → enable **Maps SDK for Android**.
2. **Credentials → Create credentials → API key**.
3. Open `android\app\src\main\AndroidManifest.xml`, find:
   ```xml
   android:value="YOUR_GOOGLE_MAPS_API_KEY"
   ```
   and replace it with your real key.

## A8. Connect a device

```powershell
flutter devices
```

- **Physical phone (best):** Settings → About phone → tap *Build number* 7× to enable Developer options → enable **USB debugging** → plug in → tap **Allow** on the phone.
- **Emulator:** Android Studio → **Device Manager** → create/start a Pixel emulator, or:
  ```powershell
  flutter emulators
  flutter emulators --launch <emulator_id>
  ```
- Emulator GPS is fake: use **Extended controls (⋯) → Location** to set a position, otherwise the map shows a placeholder.

## A9. First run

```powershell
flutter run --dart-define-from-file=dart_defines.json
```

The first Android build downloads Gradle/dependencies and can take **5–15 minutes**. Later builds are fast.

**On the phone, when prompted:**

- Location → **While using the app** at minimum; choose **Allow all the time** to demo background tracking.
- Notifications → **Allow**.
- Battery → set the app to **Unrestricted** (Xiaomi/Oppo/Vivo/Samsung aggressively kill background services).

**Inside the app (first-run checklist):**

1. Splash → Login screen → **Create Account**.
2. Register with a valid Indian number (`+91…`), password, name, email, accept terms.
3. Add **trusted contacts** (one primary, one secondary) from the Contacts tab.
4. Tap **SOS** → a 5-second countdown starts → test **Cancel** first.
5. Trigger again and let it fire → check the active-alert screen, live location, and status.
6. For the responder demo, install on a **second device** (or log in as the contact) and acknowledge / go en-route / resolve.

---

# PART B — NEXT TIME (every run, ~1 minute)

If you already did Part A, you do **not** need to touch Supabase, PATH, or the platform files again.

```powershell
cd "C:\Users\Atharv\OneDrive\Desktop\Hack Ignite\sos_app"
flutter pub get
flutter run --dart-define-from-file=dart_defines.json
```

That's it. While the app is running:

| Key | Action |
|---|---|
| `r` | Hot reload (UI/logic tweaks) |
| `R` | Hot restart (after changing globals / `dart_defines.json`) |
| `q` | Quit |

### Run from VS Code instead of a terminal (optional)

Create `.vscode/launch.json` in the repo root:

```json
{
  "version": "0.2.0",
  "configurations": [
    {
      "name": "SOS Guardian (debug)",
      "request": "launch",
      "type": "dart",
      "program": "sos_app/lib/main.dart",
      "args": ["--dart-define-from-file=sos_app/dart_defines.json"]
    }
  ]
}
```

Then press **F5**.

### Build a shareable APK

```powershell
flutter build apk --release --dart-define-from-file=dart_defines.json
```

Output: `sos_app\build\app\outputs\flutter-apk\app-release.apk`

### When to repeat extra steps

| You changed… | Do this |
|---|---|
| Dart code only | Hot reload / just `flutter run` |
| `pubspec.yaml` | `flutter pub get`, then `flutter run` |
| `dart_defines.json` | Stop app, `flutter run` again (full restart) |
| Supabase schema | Re-run the new SQL, then hot restart |
| Android manifest / Gradle files | `flutter clean` → `flutter pub get` → `flutter run` |

---

# Troubleshooting

| Symptom | Cause / Fix |
|---|---|
| `flutter : The term 'flutter' is not recognized` | Flutter `bin` not on PATH, or terminal not restarted. Use the full path, e.g. `C:\src\flutter\bin\flutter.bat`. |
| `No pubspec.yaml file found` | You are in the wrong folder. `cd` into `sos_app`. |
| `unable to find directory entry in pubspec.yaml: assets/animations/` | Do **A3**. |
| `Class MainActivity not found` / Gradle files missing / `settings.gradle` error | Do **A2**. |
| App crashes on launch with `Invalid URL` / Supabase init error | Missing or wrong `SUPABASE_URL` / `SUPABASE_ANON_KEY` in `dart_defines.json`; re-run the app. |
| `Phone signups are disabled` / registration error | Enable Phone provider in Supabase, or turn off “Confirm phone”. |
| OTP never arrives | No SMS provider configured. Disable phone confirmation for the demo, or connect Twilio. |
| `email rate limit exceeded` or similar | Supabase's built-in email/SMS limits; wait, or configure your own provider. |
| Map is grey/blank | Missing Google Maps API key (A7) or Maps SDK for Android not enabled. |
| Map shows “placeholder” card | No GPS fix yet, or emulator has no mock location (A8). |
| Location stops when screen locks | Grant **Allow all the time**, disable battery optimisation, keep the foreground-service notification visible. |
| Notifications not showing | Android 13+ needs the notification permission; enable it in app settings. |
| Gradle/AGP/NDK version errors | Open the project in Android Studio and accept SDK updates, or run `flutter clean`, then re-run. |
| Build hangs on “Running Gradle task…” | First build downloads Gradle; give it 10–15 min. Check proxy/VPN if it never finishes. |
| Weird stale errors after big changes | `flutter clean` → `flutter pub get` → `flutter run`. |
| Changes to Dart files don't appear in `git status` | The repo's `.gitignore` contains a stray `*.dart` rule. Remove that line if it bites you. |

---

# One-line cheat sheet

```powershell
# First time
cd "C:\Users\Atharv\OneDrive\Desktop\Hack Ignite\sos_app"
flutter create --platforms=android,ios --org com.hackignite --project-name sos_app .
flutter pub get
flutter run --dart-define-from-file=dart_defines.json

# Every time after that
cd "C:\Users\Atharv\OneDrive\Desktop\Hack Ignite\sos_app"
flutter run --dart-define-from-file=dart_defines.json
```

> The first-time block above assumes you have already restored the custom `AndroidManifest.xml` and created the three asset folders — see **A2** and **A3** if you skipped them.
