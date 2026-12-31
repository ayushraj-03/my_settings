import 'package:material_ui/material_ui.dart';

import '../services/preferences_service.dart';

/// Holds app-wide preference state and syncs every change with SharedPreferences.
///
/// Widgets listen to this ChangeNotifier using ListenableBuilder so changes to
/// theme mode, font size, and login preferences update the UI immediately.
class AppSettings extends ChangeNotifier {
  AppSettings(this._preferencesService);

  final PreferencesService _preferencesService;

  ThemeMode _themeMode = ThemeMode.light;
  String _fontSize = PreferencesService.defaultFontSize;
  bool _rememberMe = PreferencesService.defaultRememberMe;
  bool _isLoggedIn = PreferencesService.defaultIsLoggedIn;
  String _username = PreferencesService.defaultUsername;

  ThemeMode get themeMode => _themeMode;

  String get themeModeValue => _themeMode == ThemeMode.dark ? 'dark' : 'light';

  String get themeLabel =>
      _themeMode == ThemeMode.dark ? 'Dark Mode' : 'Light Mode';

  String get fontSize => _fontSize;

  String get fontSizeLabel {
    switch (_fontSize) {
      case 'small':
        return 'Small';
      case 'large':
        return 'Large';
      default:
        return 'Medium';
    }
  }

  /// Scale factor applied globally through MediaQuery.textScaler.
  double get fontScale {
    switch (_fontSize) {
      case 'small':
        return 0.85;
      case 'large':
        return 1.22;
      default:
        return 1.0;
    }
  }

  bool get rememberMe => _rememberMe;

  bool get isLoggedIn => _isLoggedIn;

  String get username => _username;

  /// Loads all saved preferences before the first screen is displayed.
  Future<void> loadPreferences() async {
    await _preferencesService.init();

    final savedTheme = await _preferencesService.getThemeMode();
    final savedFontSize = await _preferencesService.getFontSize();
    final savedRememberMe = await _preferencesService.getRememberMe();
    final savedIsLoggedIn = await _preferencesService.getIsLoggedIn();
    final savedUsername = await _preferencesService.getUsername();

    _themeMode = savedTheme == 'dark' ? ThemeMode.dark : ThemeMode.light;
    _fontSize = savedFontSize;
    _rememberMe = savedRememberMe;

    // Only restore a logged-in session when Remember Me is enabled and a
    // username was persisted. Otherwise, require login again on startup.
    if (savedRememberMe && savedIsLoggedIn && savedUsername.isNotEmpty) {
      _isLoggedIn = true;
      _username = savedUsername;
    } else {
      _isLoggedIn = false;
      _username = savedRememberMe ? savedUsername : '';
    }

    notifyListeners();
  }

  /// Updates the app theme immediately and saves it under 'theme_mode'.
  Future<void> setThemeMode(ThemeMode mode) async {
    final modeValue = mode == ThemeMode.dark ? 'dark' : 'light';
    await _preferencesService.setThemeMode(modeValue);
    _themeMode = mode == ThemeMode.dark ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
  }

  /// Updates the global font size immediately and saves it under 'font_size'.
  Future<void> setFontSize(String size) async {
    final safeSize = PreferencesService.validFontSizes.contains(size)
        ? size
        : PreferencesService.defaultFontSize;
    await _preferencesService.setFontSize(safeSize);
    _fontSize = safeSize;
    notifyListeners();
  }

  /// Updates the Remember Me preference and keeps persisted login keys in sync.
  Future<void> setRememberMe(bool value) async {
    await _preferencesService.setRememberMe(value);
    _rememberMe = value;

    if (_isLoggedIn) {
      if (value && _username.isNotEmpty) {
        // Persist the active session so the next restart opens HomeScreen.
        await _preferencesService.setIsLoggedIn(true);
        await _preferencesService.setUsername(_username);
      } else {
        // Keep the user in the current session, but require login on restart.
        await _preferencesService.setIsLoggedIn(false);
        await _preferencesService.clearUsername();
      }
    } else if (!value) {
      await _preferencesService.setIsLoggedIn(false);
      await _preferencesService.clearUsername();
      _username = '';
    }

    notifyListeners();
  }

  /// Performs a demo login. Only the username and preference flags are saved;
  /// passwords are never accepted or stored.
  Future<void> login({
    required String username,
    required bool rememberMe,
  }) async {
    final trimmedUsername = username.trim();

    await _preferencesService.setRememberMe(rememberMe);
    if (rememberMe) {
      await _preferencesService.setIsLoggedIn(true);
      await _preferencesService.setUsername(trimmedUsername);
    } else {
      await _preferencesService.setIsLoggedIn(false);
      await _preferencesService.clearUsername();
    }

    _rememberMe = rememberMe;
    _username = trimmedUsername;
    _isLoggedIn = true;
    notifyListeners();
  }

  /// Logs out the current session while keeping theme and font size intact.
  Future<void> logout() async {
    // Always mark is_logged_in false so restarting requires logging in again.
    await _preferencesService.setIsLoggedIn(false);
    _isLoggedIn = false;

    if (!_rememberMe) {
      await _preferencesService.clearUsername();
      _username = '';
    }

    notifyListeners();
  }
}
