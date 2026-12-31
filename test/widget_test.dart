import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_settings/main.dart';
import 'package:my_settings/providers/app_settings.dart';
import 'package:my_settings/services/preferences_service.dart';
import 'package:my_settings/widgets/college_logo.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Simulates a fresh app launch by creating new service and state instances
/// that read from the current SharedPreferences store.
Future<AppSettings> _restartApp(WidgetTester tester) async {
  // Replace the widget tree first so no old State remains mounted.
  await tester.pumpWidget(const SizedBox.shrink());
  final newService = PreferencesService();
  final newSettings = AppSettings(newService);
  await newSettings.loadPreferences();
  await tester.pumpWidget(MySettingsApp(appSettings: newSettings));
  await tester.pumpAndSettle();
  return newSettings;
}

/// Logs in through the UI with the given demo credentials.
Future<void> _loginThroughUi(
  WidgetTester tester, {
  required String username,
  required String password,
  bool rememberMe = false,
}) async {
  final fields = find.byType(TextFormField);
  await tester.enterText(fields.at(0), username);
  await tester.enterText(fields.at(1), password);

  if (rememberMe) {
    final checkbox = tester.widget<Checkbox>(find.byType(Checkbox));
    if (checkbox.value != true) {
      await tester.tap(find.byType(Checkbox));
      await tester.pumpAndSettle();
    }
  } else {
    final checkbox = tester.widget<Checkbox>(find.byType(Checkbox));
    if (checkbox.value != false) {
      await tester.tap(find.byType(Checkbox));
      await tester.pumpAndSettle();
    }
  }

  await tester.tap(find.widgetWithText(FilledButton, 'Login'));
  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test(
    'PreferencesService returns defaults and falls back on invalid values',
    () async {
      final service = PreferencesService();
      expect(await service.getThemeMode(), 'light');
      expect(await service.getFontSize(), 'medium');
      expect(await service.getRememberMe(), isFalse);
      expect(await service.getIsLoggedIn(), isFalse);
      expect(await service.getUsername(), '');

      SharedPreferences.setMockInitialValues({
        PreferencesService.themeModeKey: 'sepia',
        PreferencesService.fontSizeKey: 'huge',
      });

      final fallbackService = PreferencesService();
      expect(await fallbackService.getThemeMode(), 'light');
      expect(await fallbackService.getFontSize(), 'medium');
    },
  );

  testWidgets('1. Dark Mode persists across restart', (tester) async {
    final settings = await _restartApp(tester);
    await _loginThroughUi(
      tester,
      username: 'Ayush',
      password: 'demo-password',
      rememberMe: true,
    );

    await tester.tap(find.widgetWithText(FilledButton, 'Settings'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Dark Mode'));
    await tester.pumpAndSettle();

    expect(settings.themeMode, ThemeMode.dark);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(PreferencesService.themeModeKey), 'dark');

    // Restart and verify Dark Mode stays active immediately.
    final restarted = await _restartApp(tester);
    expect(restarted.themeMode, ThemeMode.dark);
    final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(materialApp.themeMode, ThemeMode.dark);
    expect(find.text('Dark Mode'), findsOneWidget);
  });

  testWidgets(
    '2. Large font size applies globally and persists across restart',
    (tester) async {
      // Use a compact phone viewport to make sure Large font size never overflows.
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final settings = await _restartApp(tester);
      await _loginThroughUi(
        tester,
        username: 'Ayush',
        password: 'demo-password',
        rememberMe: true,
      );

      await tester.tap(find.widgetWithText(FilledButton, 'Settings'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Large'));
      await tester.tap(find.text('Large'));
      await tester.pumpAndSettle();

      expect(settings.fontSize, 'large');
      expect(settings.fontScale, 1.22);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString(PreferencesService.fontSizeKey), 'large');

      final restarted = await _restartApp(tester);
      expect(restarted.fontSize, 'large');
      expect(find.text('Large'), findsOneWidget);

      final textScaler = MediaQuery.textScalerOf(
        tester.element(find.text('Welcome, Ayush')),
      );
      expect(textScaler.scale(10), closeTo(12.2, 0.01));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    '3. Remember Me enabled keeps user logged in and never stores password',
    (tester) async {
      await _restartApp(tester);
      await _loginThroughUi(
        tester,
        username: 'Riya',
        password: 'super-secret-password',
        rememberMe: true,
      );

      expect(find.text('Welcome, Riya'), findsOneWidget);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool(PreferencesService.rememberMeKey), isTrue);
      expect(prefs.getBool(PreferencesService.isLoggedInKey), isTrue);
      expect(prefs.getString(PreferencesService.usernameKey), 'Riya');
      expect(
        prefs.getKeys().any((k) => k.toLowerCase().contains('pass')),
        isFalse,
      );
      expect(prefs.getKeys().length, lessThanOrEqualTo(5));

      // Restart should open directly on HomeScreen.
      final restarted = await _restartApp(tester);
      expect(restarted.isLoggedIn, isTrue);
      expect(find.text('Welcome, Riya'), findsOneWidget);
    },
  );

  testWidgets(
    '4. Remember Me disabled requires login after restart (login and settings)',
    (tester) async {
      // Case A: disabled on LoginScreen.
      await _restartApp(tester);
      await _loginThroughUi(
        tester,
        username: 'Kabir',
        password: 'demo-password',
        rememberMe: false,
      );

      expect(find.text('Welcome, Kabir'), findsOneWidget);
      expect(find.text('Remember Me: Off'), findsOneWidget);

      var prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool(PreferencesService.rememberMeKey), isFalse);
      expect(prefs.getBool(PreferencesService.isLoggedInKey), isFalse);
      expect(prefs.getString(PreferencesService.usernameKey), isNull);

      await _restartApp(tester);
      expect(find.widgetWithText(FilledButton, 'Login'), findsOneWidget);
      expect(find.text('Welcome, Kabir'), findsNothing);

      // Case B: log in with Remember Me enabled, then toggle it off in Settings.
      await _loginThroughUi(
        tester,
        username: 'Kabir',
        password: 'demo-password',
        rememberMe: true,
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Settings'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byType(SwitchListTile));
      await tester.tap(find.byType(SwitchListTile));
      await tester.pumpAndSettle();

      expect(
        find.text('Disabled — login required after restart'),
        findsOneWidget,
      );
      prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool(PreferencesService.rememberMeKey), isFalse);
      expect(prefs.getBool(PreferencesService.isLoggedInKey), isFalse);

      await _restartApp(tester);
      expect(find.widgetWithText(FilledButton, 'Login'), findsOneWidget);
    },
  );

  testWidgets('5. All three preferences persist independently', (tester) async {
    await _restartApp(tester);
    await _loginThroughUi(
      tester,
      username: 'Meera',
      password: 'demo-password',
      rememberMe: true,
    );

    await tester.tap(find.widgetWithText(FilledButton, 'Settings'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Dark Mode'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Small'));
    await tester.tap(find.text('Small'));
    await tester.pumpAndSettle();

    // Disable Remember Me; theme and font size must remain Dark + Small.
    await tester.ensureVisible(find.byType(SwitchListTile));
    await tester.tap(find.byType(SwitchListTile));
    await tester.pumpAndSettle();

    final restarted = await _restartApp(tester);
    expect(restarted.isLoggedIn, isFalse);
    expect(restarted.themeMode, ThemeMode.dark);
    expect(restarted.fontSize, 'small');
    expect(restarted.rememberMe, isFalse);

    // Login screen should still reflect Dark Mode and Small font size.
    final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(materialApp.themeMode, ThemeMode.dark);
    final textScaler = MediaQuery.textScalerOf(
      tester.element(find.text('MySettings')),
    );
    expect(textScaler.scale(10), closeTo(8.5, 0.01));
  });

  testWidgets('6. Logout requires login again and preserves theme/font', (
    tester,
  ) async {
    await _restartApp(tester);
    await _loginThroughUi(
      tester,
      username: 'Aarav',
      password: 'demo-password',
      rememberMe: true,
    );

    await tester.tap(find.widgetWithText(FilledButton, 'Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dark Mode'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Large'));
    await tester.tap(find.text('Large'));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();

    // Cancel logout dialog keeps user on HomeScreen.
    await tester.ensureVisible(find.widgetWithText(OutlinedButton, 'Logout'));
    await tester.tap(find.widgetWithText(OutlinedButton, 'Logout'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome, Aarav'), findsOneWidget);

    // Confirm logout returns to LoginScreen and clears is_logged_in.
    await tester.tap(find.widgetWithText(OutlinedButton, 'Logout'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.widgetWithText(FilledButton, 'Logout'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.widgetWithText(FilledButton, 'Login'), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool(PreferencesService.isLoggedInKey), isFalse);
    expect(prefs.getString(PreferencesService.themeModeKey), 'dark');
    expect(prefs.getString(PreferencesService.fontSizeKey), 'large');
    expect(prefs.getBool(PreferencesService.rememberMeKey), isTrue);

    // Username is pre-filled when Remember Me is enabled, yet login is required.
    final restarted = await _restartApp(tester);
    expect(restarted.isLoggedIn, isFalse);
    expect(restarted.themeMode, ThemeMode.dark);
    expect(restarted.fontSize, 'large');
    expect(find.text('Aarav'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Login'), findsOneWidget);
  });

  testWidgets('7. Light and dark themes apply distinct surface colors', (
    tester,
  ) async {
    await _restartApp(tester);

    final lightScaffold = tester.widget<Scaffold>(find.byType(Scaffold));
    final lightTheme = Theme.of(tester.element(find.byWidget(lightScaffold)));
    expect(lightTheme.brightness, Brightness.light);
    expect(lightTheme.scaffoldBackgroundColor, const Color(0xFFF6F7F9));

    await _loginThroughUi(
      tester,
      username: 'Neha',
      password: 'demo-password',
      rememberMe: true,
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dark Mode'));
    await tester.pumpAndSettle();

    final darkScaffold = tester.widget<Scaffold>(find.byType(Scaffold));
    final darkTheme = Theme.of(tester.element(find.byWidget(darkScaffold)));
    expect(darkTheme.brightness, Brightness.dark);
    expect(darkTheme.scaffoldBackgroundColor, const Color(0xFF12151A));
  });

  testWidgets('LoginScreen validates empty username and password', (
    tester,
  ) async {
    await _restartApp(tester);
    await tester.tap(find.widgetWithText(FilledButton, 'Login'));
    await tester.pumpAndSettle();

    expect(find.text('Please enter a username.'), findsOneWidget);
    expect(find.text('Please enter a password.'), findsOneWidget);
  });

  testWidgets(
    'College logo and branding render cleanly in light and dark mode',
    (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await _restartApp(tester);

      // Login screen in Light Mode uses the light crest asset.
      expect(
        find.text("St. Xavier's College (Autonomous), Mumbai"),
        findsOneWidget,
      );
      final loginImage = tester.widget<Image>(find.byType(Image));
      expect(
        (loginImage.image as AssetImage).assetName,
        CollegeLogo.lightAsset,
      );
      expect(tester.takeException(), isNull);

      // Home screen in Light Mode displays header crest and college name.
      await _loginThroughUi(
        tester,
        username: 'Ayush',
        password: 'demo-password',
        rememberMe: true,
      );
      expect(
        find.text("St. Xavier's College (Autonomous), Mumbai"),
        findsOneWidget,
      );
      final homeLightImage = tester.widget<Image>(find.byType(Image));
      expect(
        (homeLightImage.image as AssetImage).assetName,
        CollegeLogo.lightAsset,
      );

      // Settings screen displays About Project details.
      await tester.tap(find.widgetWithText(FilledButton, 'Settings'));
      await tester.pumpAndSettle();
      expect(find.text('About Project'), findsOneWidget);
      expect(find.text('App: MySettings'), findsOneWidget);
      expect(
        find.text("College: St. Xavier's College (Autonomous), Mumbai"),
        findsOneWidget,
      );
      expect(
        find.text('Subject: Mobile Application Development'),
        findsOneWidget,
      );
      expect(
        find.text('Topic: Local Data Storage with SharedPreferences'),
        findsOneWidget,
      );

      // Switch to Dark Mode + Large font and verify dark crest loads with no overflow.
      await tester.tap(find.text('Dark Mode'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Large'));
      await tester.tap(find.text('Large'));
      await tester.pumpAndSettle();
      await tester.pageBack();
      await tester.pumpAndSettle();

      final homeDarkImage = tester.widget<Image>(find.byType(Image));
      expect(
        (homeDarkImage.image as AssetImage).assetName,
        CollegeLogo.darkAsset,
      );
      expect(tester.takeException(), isNull);
    },
  );
}
