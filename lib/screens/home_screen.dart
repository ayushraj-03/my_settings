import 'package:material_ui/material_ui.dart';

import '../providers/app_settings.dart';
import '../widgets/college_logo.dart';
import '../widgets/preference_section.dart';
import 'login_screen.dart';
import 'settings_screen.dart';

/// Displays the logged-in user and the currently active preferences.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.appSettings});

  final AppSettings appSettings;

  void _openSettings(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SettingsScreen(appSettings: appSettings),
      ),
    );
  }

  Future<void> _confirmAndLogout(BuildContext context) async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Logout'),
          content: const Text(
            'Are you sure you want to log out of MySettings?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Logout'),
            ),
          ],
        );
      },
    );

    if (shouldLogout != true) return;

    await appSettings.logout();
    if (!context.mounted) return;

    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => LoginScreen(appSettings: appSettings),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appSettings,
      builder: (context, _) {
        final theme = Theme.of(context);
        final colorScheme = theme.colorScheme;
        final isDark = appSettings.themeMode == ThemeMode.dark;

        return Scaffold(
          appBar: AppBar(
            toolbarHeight: 68,
            title: Row(
              children: [
                const CollegeLogo(height: 36),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'MySettings',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        "St. Xavier's College (Autonomous), Mumbai",
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w400,
                          height: 1.15,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            actions: [
              IconButton(
                tooltip: 'Settings',
                icon: const Icon(Icons.settings_outlined),
                onPressed: () => _openSettings(context),
              ),
            ],
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Welcome, ${appSettings.username}',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Your saved preferences are restored automatically when the app opens.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 24),
                      PreferenceSection(
                        title: 'Current Preferences',
                        children: [
                          ListTile(
                            leading: Icon(
                              isDark
                                  ? Icons.dark_mode_outlined
                                  : Icons.light_mode_outlined,
                            ),
                            title: const Text('Theme'),
                            subtitle: Text(appSettings.themeLabel),
                          ),
                          ListTile(
                            leading: const Icon(Icons.text_fields),
                            title: const Text('Font Size'),
                            subtitle: Text(appSettings.fontSizeLabel),
                          ),
                          ListTile(
                            leading: Icon(
                              appSettings.rememberMe
                                  ? Icons.bookmark_outlined
                                  : Icons.bookmark_border,
                            ),
                            title: const Text('Login Preference'),
                            subtitle: Text(
                              appSettings.rememberMe
                                  ? 'Remember Me: On'
                                  : 'Remember Me: Off',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      FilledButton.icon(
                        onPressed: () => _openSettings(context),
                        icon: const Icon(Icons.settings_outlined),
                        label: const Text('Settings'),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: () => _confirmAndLogout(context),
                        icon: const Icon(Icons.logout),
                        label: const Text('Logout'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
