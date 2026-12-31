import 'package:shared_preferences/shared_preferences.dart';

/// Handles all local key-value storage using SharedPreferences.
///
/// Stored keys:
/// - theme_mode (String): 'light' or 'dark'
/// - font_size (String): 'small', 'medium', or 'large'
/// - remember_me (bool): whether the user wants login persisted across restarts
/// - is_logged_in (bool): whether the user is currently saved as logged in
/// - username (String): demo username (passwords are never stored)
class PreferencesService {
  static const String themeModeKey = 'theme_mode';
  static const String fontSizeKey = 'font_size';
  static const String rememberMeKey = 'remember_me';
  static const String isLoggedInKey = 'is_logged_in';
  static const String usernameKey = 'username';

  // Default values used when no preference has been saved yet.
  static const String defaultThemeMode = 'light';
  static const String defaultFontSize = 'medium';
  static const bool defaultRememberMe = false;
  static const bool defaultIsLoggedIn = false;
  static const String defaultUsername = '';

  static const Set<String> validThemeModes = {'light', 'dark'};
  static const Set<String> validFontSizes = {'small', 'medium', 'large'};

  // Cached SharedPreferences instance so repeated reads/writes stay fast.
  SharedPreferences? _prefs;

  /// Loads the platform SharedPreferences instance.
  Future<SharedPreferences> _getPrefs() async {
    return _prefs ??= await SharedPreferences.getInstance();
  }

  /// Pre-initializes SharedPreferences before the app renders its first screen.
  Future<void> init() async {
    await _getPrefs();
  }

  /// Reads the saved theme mode ('light' or 'dark').
  Future<String> getThemeMode() async {
    final prefs = await _getPrefs();
    final value = prefs.getString(themeModeKey);
    if (value != null && validThemeModes.contains(value)) {
      return value;
    }
    return defaultThemeMode;
  }

  /// Saves the selected theme mode ('light' or 'dark').
  Future<void> setThemeMode(String mode) async {
    final prefs = await _getPrefs();
    final safeMode = validThemeModes.contains(mode) ? mode : defaultThemeMode;
    await prefs.setString(themeModeKey, safeMode);
  }

  /// Reads the saved font size ('small', 'medium', or 'large').
  Future<String> getFontSize() async {
    final prefs = await _getPrefs();
    final value = prefs.getString(fontSizeKey);
    if (value != null && validFontSizes.contains(value)) {
      return value;
    }
    return defaultFontSize;
  }

  /// Saves the selected font size ('small', 'medium', or 'large').
  Future<void> setFontSize(String size) async {
    final prefs = await _getPrefs();
    final safeSize = validFontSizes.contains(size) ? size : defaultFontSize;
    await prefs.setString(fontSizeKey, safeSize);
  }

  /// Reads whether the Remember Me option is enabled.
  Future<bool> getRememberMe() async {
    final prefs = await _getPrefs();
    return prefs.getBool(rememberMeKey) ?? defaultRememberMe;
  }

  /// Saves the Remember Me option.
  Future<void> setRememberMe(bool value) async {
    final prefs = await _getPrefs();
    await prefs.setBool(rememberMeKey, value);
  }

  /// Reads the saved login state flag.
  Future<bool> getIsLoggedIn() async {
    final prefs = await _getPrefs();
    return prefs.getBool(isLoggedInKey) ?? defaultIsLoggedIn;
  }

  /// Saves the login state flag.
  Future<void> setIsLoggedIn(bool value) async {
    final prefs = await _getPrefs();
    await prefs.setBool(isLoggedInKey, value);
  }

  /// Reads the saved username (returns empty string if not saved).
  Future<String> getUsername() async {
    final prefs = await _getPrefs();
    return prefs.getString(usernameKey) ?? defaultUsername;
  }

  /// Saves the username locally. Passwords must never be passed or stored here.
  Future<void> setUsername(String username) async {
    final prefs = await _getPrefs();
    await prefs.setString(usernameKey, username);
  }

  /// Removes the saved username from SharedPreferences.
  Future<void> clearUsername() async {
    final prefs = await _getPrefs();
    await prefs.remove(usernameKey);
  }
}
