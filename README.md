# MySettings — Local Data Storage with SharedPreferences

A Flutter mobile application developed for **Mobile Application Development** at **St. Xavier's College (Autonomous), Mumbai**, demonstrating local key-value persistence using the `shared_preferences` package.

- **College:** St. Xavier's College (Autonomous), Mumbai
- **Subject:** Mobile Application Development
- **Topic:** Local Data Storage with SharedPreferences
- **Live Demo:** https://ayushraj-03.github.io/my_settings/

## Aim and Objectives

**Aim:** To implement local key-value data persistence in Flutter using `SharedPreferences` without any backend, Firebase, or external database.

**Objectives:**
- Save and restore the user's theme preference (Light Mode / Dark Mode).
- Save and restore the user's font size preference (Small / Medium / Large) across all screens.
- Save and restore the user's login preference (Remember Me) and demo username.
- Load saved preferences asynchronously before displaying the initial screen.
- Ensure passwords are never stored locally.

## Technologies Used

- **Flutter** (3.50.1) and **Dart** (3.14.0)
- **Material Design 3** (`material_ui` package)
- **`shared_preferences`** (`^2.5.6`) for local key-value storage
- **`ChangeNotifier`** + **`ListenableBuilder`** for simple state updates across screens

No Firebase, backend server, or external SQL/NoSQL database is used.

## What is SharedPreferences?

`SharedPreferences` is a Flutter plugin for persisting small amounts of simple data (like settings, flags, and user preferences) directly on the device as key-value pairs. On each platform it stores data using native lightweight storage:
- **Android:** `SharedPreferences` (XML file inside the app's private data directory)
- **iOS:** `NSUserDefaults`
- **Web:** Browser `localStorage`

It is ideal for lightweight settings, not for large datasets or sensitive secrets such as passwords.

## What is Key-Value Storage?

Key-value storage saves each item as a pair consisting of a unique string **key** (the name used to look up the value) and its **value** (a simple data type such as `String`, `bool`, `int`, `double`, or `List<String>`).

Keys used in **MySettings**:

| Key | Type | Possible Values | Default | Purpose |
| --- | --- | --- | --- | --- |
| `theme_mode` | `String` | `"light"` / `"dark"` | `"light"` | Stores the selected app theme |
| `font_size` | `String` | `"small"` / `"medium"` / `"large"` | `"medium"` | Stores the selected global font size |
| `remember_me` | `bool` | `true` / `false` | `false` | Controls whether login persists after restart |
| `is_logged_in` | `bool` | `true` / `false` | `false` | Tracks whether the session should auto-open Home |
| `username` | `String` | Any non-empty string | `""` | Stores the demo username (never the password) |

## Application Features

1. **Login Screen**
   - Displays the official St. Xavier's College (Autonomous), Mumbai crest and college name above a subtle divider.
   - Clean demo login form with Username, Password (with show/hide toggle), Remember Me checkbox, and Login button.
   - Validates that neither field is empty.
   - Passwords are cleared immediately and never stored.
   - If **Remember Me** is enabled, `is_logged_in` and `username` are saved so restarting opens the Home screen directly.
   - If **Remember Me** is disabled, restarting returns to the Login screen.

2. **Home Screen**
   - Shows the small college crest and college name in the app header.
   - Greets the logged-in user by username.
   - Shows the active Theme, Font Size, and Login Preference (`Remember Me: On` / `Off`).
   - Provides **Settings** and **Logout** buttons (with a confirmation dialog before logging out).
   - Logging out sets `is_logged_in` to `false` while keeping theme and font size preferences intact.

3. **Settings Screen**
   - **Theme:** Switch immediately between Light Mode and Dark Mode.
   - **Font Size:** Switch immediately between Small (`0.85x`), Medium (`1.0x`), and Large (`1.22x`), applied globally through `MediaQuery.textScaler` with a live preview sentence.
   - **Login Preferences:** Toggle Remember Me on or off and view the current saved preference status.
   - **About Project:** Displays the app name, college name, subject, and topic.

## Project Structure

```text
assets/
  images/
    st_xaviers_logo.png           # Official crest (light theme) from xaviers.edu
    st_xaviers_logo_dark.png      # Official crest (dark theme) from xaviers.edu
lib/
  main.dart                       # Initializes Flutter, loads saved preferences, configures themes & font scale
  providers/
    app_settings.dart             # ChangeNotifier holding app state and syncing with PreferencesService
  services/
    preferences_service.dart      # All SharedPreferences read, write, remove, and default-value logic
  screens/
    login_screen.dart             # College header, demo login form, and Remember Me checkbox
    home_screen.dart              # App bar with crest, welcome screen, preferences summary, Settings & Logout
    settings_screen.dart          # Theme, Font Size, Remember Me controls, and About Project section
  widgets/
    college_logo.dart             # Theme-aware official college crest widget
    preference_section.dart       # Reusable titled bordered section widget
test/
  widget_test.dart                # Unit and widget tests covering all 7 persistence scenarios
```

## How to Run the Project

1. Make sure Flutter is installed and check available devices:
   ```bash
   flutter doctor
   flutter devices
   ```

2. Clone the repository, enter the project directory, and fetch packages:
   ```bash
   git clone https://github.com/ayushraj-03/my_settings.git
   cd my_settings
   flutter pub get
   ```

3. Run static analysis and tests:
   ```bash
   flutter analyze
   flutter test
   ```

4. Run the application:
   - On a connected **Android emulator or physical device** (once Android SDK/Studio is installed):
     ```bash
     flutter run
     ```
   - On **Google Chrome** (works without Android Studio):
     ```bash
     flutter run -d chrome
     ```
   - To build a release APK for Android:
     ```bash
     flutter build apk --release
     ```

## Notes

- Official crest images are sourced from the St. Xavier's College (Autonomous), Mumbai website (`https://xaviers.edu/`):
  - Light theme: `https://xaviers.edu/wp-content/uploads/2024/06/St.-Xaviers-College-Mumbai-Logo.png`
  - Dark theme: `https://xaviers.edu/wp-content/uploads/2024/08/St.-Xaviers-College-Autonomous-Crest-dark-background.png`
- This project uses a demonstration login for educational purposes only. Never store real passwords or tokens in `SharedPreferences` (use encrypted storage such as `flutter_secure_storage` or proper backend authentication in production apps).
- See [PROJECT_EXPLANATION.md](PROJECT_EXPLANATION.md) for file-by-file explanations and viva Q&A.
