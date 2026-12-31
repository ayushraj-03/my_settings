import 'package:material_ui/material_ui.dart';

import 'providers/app_settings.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'services/preferences_service.dart';

Future<void> main() async {
  // Required before calling async plugins like SharedPreferences prior to runApp.
  WidgetsFlutterBinding.ensureInitialized();

  final preferencesService = PreferencesService();
  final appSettings = AppSettings(preferencesService);

  // Restore saved theme, font size, and login state before showing the first screen.
  await appSettings.loadPreferences();

  runApp(MySettingsApp(appSettings: appSettings));
}

/// Root widget that applies the active theme and font scale across all screens.
class MySettingsApp extends StatefulWidget {
  const MySettingsApp({super.key, required this.appSettings});

  final AppSettings appSettings;

  @override
  State<MySettingsApp> createState() => _MySettingsAppState();
}

class _MySettingsAppState extends State<MySettingsApp> {
  // Snapshot taken once at startup so login/logout transitions use Navigator
  // cleanly without recreating the root route on unrelated settings changes.
  late final bool _startOnHome;

  @override
  void initState() {
    super.initState();
    _startOnHome = widget.appSettings.isLoggedIn;
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.appSettings,
      builder: (context, _) {
        return MaterialApp(
          title: 'MySettings',
          debugShowCheckedModeBanner: false,
          theme: _buildLightTheme(),
          darkTheme: _buildDarkTheme(),
          themeMode: widget.appSettings.themeMode,
          builder: (context, child) {
            final mediaQuery = MediaQuery.of(context);
            return MediaQuery(
              // Apply the user's font size preference globally.
              data: mediaQuery.copyWith(
                textScaler: TextScaler.linear(widget.appSettings.fontScale),
              ),
              child: child ?? const SizedBox.shrink(),
            );
          },
          home: _startOnHome
              ? HomeScreen(appSettings: widget.appSettings)
              : LoginScreen(appSettings: widget.appSettings),
        );
      },
    );
  }

  ThemeData _buildLightTheme() {
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: Color(0xFF1F5AA6),
      onPrimary: Colors.white,
      primaryContainer: Color(0xFFE6EEF8),
      onPrimaryContainer: Color(0xFF143D73),
      secondary: Color(0xFF475569),
      onSecondary: Colors.white,
      secondaryContainer: Color(0xFFE8ECF1),
      onSecondaryContainer: Color(0xFF1E293B),
      error: Color(0xFFB42318),
      onError: Colors.white,
      surface: Colors.white,
      onSurface: Color(0xFF1B2430),
      onSurfaceVariant: Color(0xFF5C6773),
      outline: Color(0xFFBCC5CF),
      outlineVariant: Color(0xFFDCE1E7),
    );

    return _buildSharedTheme(
      colorScheme: colorScheme,
      scaffoldBackground: const Color(0xFFF6F7F9),
    );
  }

  ThemeData _buildDarkTheme() {
    const colorScheme = ColorScheme(
      brightness: Brightness.dark,
      primary: Color(0xFF6DA3EB),
      onPrimary: Color(0xFF0D2545),
      primaryContainer: Color(0xFF1E324D),
      onPrimaryContainer: Color(0xFFD6E6FA),
      secondary: Color(0xFF9AA5B1),
      onSecondary: Color(0xFF1A2027),
      secondaryContainer: Color(0xFF28303A),
      onSecondaryContainer: Color(0xFFDDE3EA),
      error: Color(0xFFF97066),
      onError: Color(0xFF4A120E),
      surface: Color(0xFF1C2128),
      onSurface: Color(0xFFE6EDF3),
      onSurfaceVariant: Color(0xFF9AA5B1),
      outline: Color(0xFF444C56),
      outlineVariant: Color(0xFF30363D),
    );

    return _buildSharedTheme(
      colorScheme: colorScheme,
      scaffoldBackground: const Color(0xFF12151A),
    );
  }

  ThemeData _buildSharedTheme({
    required ColorScheme colorScheme,
    required Color scaffoldBackground,
  }) {
    final borderShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(8),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: scaffoldBackground,
      appBarTheme: AppBarTheme(
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        shape: Border(bottom: BorderSide(color: colorScheme.outlineVariant)),
      ),
      dividerTheme: DividerThemeData(
        color: colorScheme.outlineVariant,
        thickness: 1,
        space: 1,
      ),
      listTileTheme: ListTileThemeData(
        iconColor: colorScheme.onSurfaceVariant,
        subtitleTextStyle: TextStyle(
          color: colorScheme.onSurfaceVariant,
          fontSize: 13.5,
        ),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: scaffoldBackground,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: colorScheme.outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: colorScheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: colorScheme.primary, width: 1.5),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
          shape: borderShape,
          elevation: 0,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
          shape: borderShape,
          side: BorderSide(color: colorScheme.outline),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: colorScheme.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: colorScheme.outlineVariant),
        ),
      ),
    );
  }
}
