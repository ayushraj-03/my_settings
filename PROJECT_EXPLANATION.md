# Project Explanation & Viva Guide — MySettings

This guide explains how **MySettings** is structured, how `SharedPreferences` saves and restores data, and how to answer common college viva questions clearly.

---

## 1. Explanation of Each Dart File

### `lib/services/preferences_service.dart`
- Centralizes all `SharedPreferences` operations in one class so UI screens never call `SharedPreferences.getInstance()` directly.
- Declares constants for all five storage keys (`theme_mode`, `font_size`, `remember_me`, `is_logged_in`, `username`) and their default values.
- Caches the `SharedPreferences` instance in `_prefs` after calling `SharedPreferences.getInstance()`.
- Validates values read for `theme_mode` and `font_size` so unexpected values safely fall back to `'light'` and `'medium'`.
- Provides clear async getters and setters (`getThemeMode`, `setThemeMode`, `getFontSize`, `setFontSize`, `getRememberMe`, `setRememberMe`, `getIsLoggedIn`, `setIsLoggedIn`, `getUsername`, `setUsername`, `clearUsername`).

### `lib/providers/app_settings.dart`
- Extends `ChangeNotifier` to store the active app settings in memory and notify widgets whenever a setting changes.
- Calls `PreferencesService` to load all saved values inside `loadPreferences()`.
- Exposes readable getters such as `themeMode`, `themeLabel`, `fontSize`, `fontSizeLabel`, `fontScale`, `rememberMe`, `isLoggedIn`, and `username`.
- Implements `setThemeMode`, `setFontSize`, `setRememberMe`, `login`, and `logout` so every user action updates both persistent storage and the active UI.
- Never accepts or stores a password.

### `lib/main.dart`
- Calls `WidgetsFlutterBinding.ensureInitialized()` before `await appSettings.loadPreferences()` because `SharedPreferences` uses platform channels asynchronously before `runApp()`.
- Creates `PreferencesService` and `AppSettings`, loads saved data, and then calls `runApp(MySettingsApp(appSettings: appSettings))`.
- Captures `_startOnHome = widget.appSettings.isLoggedIn` once in `initState()` so the app opens directly on `HomeScreen` when a remembered session exists, or `LoginScreen` otherwise.
- Uses `ListenableBuilder` around `MaterialApp` so changing `themeMode` or `fontScale` rebuilds the app theme and global `MediaQuery.textScaler` immediately across every screen.
- Defines `_buildLightTheme()` and `_buildDarkTheme()` using clean Material 3 colors and subtle borders.

### `lib/widgets/preference_section.dart`
- A small reusable widget that displays a section heading above one bordered container with hairline dividers between rows.
- Keeps `HomeScreen` and `SettingsScreen` clean and avoids duplicating container and divider styling.

### `lib/screens/login_screen.dart`
- Displays the app icon, `MySettings` title, Username field, Password field (with visibility toggle), Remember Me checkbox, and Login button.
- Pre-fills the username and checkbox if `rememberMe` was previously enabled.
- Uses a `Form` and `GlobalKey<FormState>` to validate that username and password are not empty.
- Clears `_passwordController` right away and calls `appSettings.login(username: username, rememberMe: _rememberMe)`.
- Navigates to `HomeScreen` using `Navigator.pushReplacement` so pressing Back does not return to the login form.

### `lib/screens/home_screen.dart`
- Uses `ListenableBuilder` to reflect live changes to Theme, Font Size, and Remember Me.
- Displays a greeting with the username, a `PreferenceSection` summarizing the three preferences, a **Settings** button, and a **Logout** button.
- Shows a confirmation `AlertDialog` before calling `appSettings.logout()` and navigating back to `LoginScreen` with `pushReplacement`.

### `lib/screens/settings_screen.dart`
- Contains three `PreferenceSection` blocks:
  - **Theme:** `RadioGroup<ThemeMode>` with Light Mode and Dark Mode `RadioListTile` options.
  - **Font Size:** `RadioGroup<String>` with Small, Medium, and Large options plus a preview text line.
  - **Login Preferences:** `SwitchListTile` for Remember Me and a status row showing whether it is enabled or disabled.
- Every tap calls the matching async method on `AppSettings`, saving immediately to `SharedPreferences`.

### `test/widget_test.dart`
- Simulates real app restarts by creating fresh `PreferencesService` and `AppSettings` instances and pumping a new `MySettingsApp` widget tree.
- Tests defaults, invalid-value fallback, Dark Mode persistence, Large font size scaling and overflow safety on a 360x800 screen, Remember Me on/off behavior, independent persistence, Logout behavior, theme colors, and empty-form validation.

---

## 2. How SharedPreferences Saves Data

Whenever a user changes a setting or logs in, the screen calls a method in `AppSettings`, which delegates to `PreferencesService`:

```dart
final prefs = await _getPrefs(); // Calls SharedPreferences.getInstance()
await prefs.setString('theme_mode', 'dark');
await prefs.setString('font_size', 'large');
await prefs.setBool('remember_me', true);
await prefs.setBool('is_logged_in', true);
await prefs.setString('username', 'Ayush');
```

After saving, `AppSettings` updates its in-memory fields and calls `notifyListeners()`. Every `ListenableBuilder` listening to `appSettings` rebuilds immediately.

---

## 3. How SharedPreferences Retrieves Data

Each read is asynchronous (`Future`) and supplies a safe default value using `??` when a key does not exist yet:

```dart
final rememberMe = prefs.getBool('remember_me') ?? false;
final isLoggedIn = prefs.getBool('is_logged_in') ?? false;
final username = prefs.getString('username') ?? '';
```

For `theme_mode` and `font_size`, `PreferencesService` also checks that the loaded value is in `validThemeModes` (`{'light', 'dark'}`) or `validFontSizes` (`{'small', 'medium', 'large'}`). If a key is missing or unexpected, it falls back to `'light'` and `'medium'`.

---

## 4. How Preferences Are Restored After Restarting

1. The user closes and reopens the app, so `main()` starts from scratch.
2. `WidgetsFlutterBinding.ensureInitialized()` prepares Flutter's platform bindings so plugins can run before `runApp()`.
3. `await appSettings.loadPreferences()` reads all five keys from `SharedPreferences`.
4. `AppSettings` sets:
   - `_themeMode` from `theme_mode`
   - `_fontSize` from `font_size`
   - `_rememberMe` from `remember_me`
   - `_isLoggedIn = true` **only if** `remember_me == true`, `is_logged_in == true`, and `username` is not empty.
5. `runApp(MySettingsApp(appSettings: appSettings))` runs only **after** loading finishes, so the app shows the right theme, font size, and starting screen immediately with no flash.

### How Login, Remember Me, and Logout Work Together

- **Login with Remember Me ON:** Saves `remember_me = true`, `is_logged_in = true`, `username = <name>`. Restarting opens `HomeScreen`.
- **Login with Remember Me OFF:** Saves `remember_me = false`, `is_logged_in = false`, and removes `username`. The user enters `HomeScreen` for the current session only; restarting opens `LoginScreen`.
- **Turning Remember Me OFF inside Settings while logged in:** Saves `remember_me = false`, `is_logged_in = false`, and removes `username` from storage. The user stays on screen during the current session, and must log in again after restarting.
- **Logout:** Always sets `is_logged_in = false` so restarting requires login again. Theme and font size are never reset on logout. If `remember_me` is `false`, `username` is also removed; if `remember_me` is `true`, the username remains saved to pre-fill the login box (but the user still must log in again).

---

## 5. Viva Questions and Simple Answers

**Q1. What is SharedPreferences in Flutter?**
It is a plugin for storing small amounts of simple key-value data locally on the device, such as theme mode, font size, or user flags.

**Q2. What data types does SharedPreferences support?**
Five types: `int`, `double`, `bool`, `String`, and `List<String>`.

**Q3. Where does SharedPreferences store data?**
On Android it stores an XML file in the app's private internal storage (`SharedPreferences`). On iOS it uses `NSUserDefaults`, and on web it uses browser `localStorage`.

**Q4. Why do we use `async` and `await` with SharedPreferences?**
Reading from and writing to disk/platform storage takes time and cannot block the UI thread, so methods like `getInstance()`, `setString()`, and `setBool()` return a `Future`.

**Q5. Why is `WidgetsFlutterBinding.ensureInitialized()` needed in `main()`?**
Because we call `await appSettings.loadPreferences()` before `runApp()`. Flutter's engine binding must be initialized before invoking asynchronous platform plugins like `SharedPreferences`.

**Q6. What happens if a key does not exist yet in SharedPreferences?**
The getter returns `null`. We use the null-coalescing operator (`??`) to provide a sensible default value (for example, `false` for `remember_me` or `'light'` for `theme_mode`).

**Q7. Why did you create a separate `PreferencesService` class?**
For separation of concerns. It keeps all storage keys, default values, and `SharedPreferences` calls in one place so the code is easier to read, test, and maintain.

**Q8. How does font size apply throughout the entire app?**
In `main.dart`, `MaterialApp`'s `builder` wraps the app in a `MediaQuery` whose `textScaler` is set to `TextScaler.linear(appSettings.fontScale)` (`0.85` for Small, `1.0` for Medium, `1.22` for Large).

**Q9. How does the theme change immediately without restarting?**
`AppSettings` extends `ChangeNotifier` and calls `notifyListeners()` after updating `theme_mode`. `MySettingsApp` wraps `MaterialApp` in a `ListenableBuilder`, so Flutter rebuilds `MaterialApp` with the new `themeMode` right away.

**Q10. Why should passwords never be stored in SharedPreferences?**
`SharedPreferences` stores data in plain text without encryption. Passwords should never be saved in it; real apps use backend authentication and encrypted storage (like Keystore/Keychain via `flutter_secure_storage`) for tokens.

**Q11. What is the difference between `Navigator.push` and `Navigator.pushReplacement`?**
`push` adds a new screen on top so the user can press Back (used for opening `SettingsScreen`). `pushReplacement` replaces the current screen so the user cannot navigate back to `LoginScreen` after logging in or back to `HomeScreen` after logging out.

**Q12. What is the difference between `prefs.remove(key)` and `prefs.clear()`?**
`remove(key)` deletes only one specific key (we use it for `username`), whereas `clear()` deletes every saved preference, which would accidentally wipe theme and font size too.
