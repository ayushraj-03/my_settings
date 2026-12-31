import 'package:material_ui/material_ui.dart';

import '../providers/app_settings.dart';
import '../widgets/preference_section.dart';

/// Allows the user to update theme mode, font size, and Remember Me settings.
/// Every change is saved immediately to SharedPreferences.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.appSettings});

  final AppSettings appSettings;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appSettings,
      builder: (context, _) {
        final theme = Theme.of(context);
        final colorScheme = theme.colorScheme;

        return Scaffold(
          appBar: AppBar(title: const Text('Settings')),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Theme setting (saved under 'theme_mode').
                      RadioGroup<ThemeMode>(
                        groupValue: appSettings.themeMode,
                        onChanged: (value) {
                          if (value != null) {
                            appSettings.setThemeMode(value);
                          }
                        },
                        child: const PreferenceSection(
                          title: 'Theme',
                          children: [
                            RadioListTile<ThemeMode>(
                              value: ThemeMode.light,
                              secondary: Icon(Icons.light_mode_outlined),
                              title: Text('Light Mode'),
                              subtitle: Text(
                                'Bright background with dark text',
                              ),
                            ),
                            RadioListTile<ThemeMode>(
                              value: ThemeMode.dark,
                              secondary: Icon(Icons.dark_mode_outlined),
                              title: Text('Dark Mode'),
                              subtitle: Text('Dark surface for low-light use'),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      // Font size setting (saved under 'font_size').
                      RadioGroup<String>(
                        groupValue: appSettings.fontSize,
                        onChanged: (value) {
                          if (value != null) {
                            appSettings.setFontSize(value);
                          }
                        },
                        child: PreferenceSection(
                          title: 'Font Size',
                          children: [
                            const RadioListTile<String>(
                              value: 'small',
                              title: Text('Small'),
                              subtitle: Text('Compact text across the app'),
                            ),
                            const RadioListTile<String>(
                              value: 'medium',
                              title: Text('Medium'),
                              subtitle: Text('Standard readable size'),
                            ),
                            const RadioListTile<String>(
                              value: 'large',
                              title: Text('Large'),
                              subtitle: Text('Larger text for easier reading'),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(16),
                              child: Text(
                                'Preview: This sample text reflects your chosen font size.',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      // Login preference (saved under 'remember_me').
                      PreferenceSection(
                        title: 'Login Preferences',
                        children: [
                          SwitchListTile(
                            value: appSettings.rememberMe,
                            onChanged: (value) =>
                                appSettings.setRememberMe(value),
                            title: const Text('Remember Me'),
                            subtitle: const Text(
                              'Keep login active after restarting the app',
                            ),
                          ),
                          ListTile(
                            leading: Icon(
                              appSettings.rememberMe
                                  ? Icons.check_circle_outline
                                  : Icons.info_outline,
                            ),
                            title: const Text('Current preference'),
                            subtitle: Text(
                              appSettings.rememberMe
                                  ? 'Enabled — stays logged in as ${appSettings.username}'
                                  : 'Disabled — login required after restart',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      PreferenceSection(
                        title: 'About Project',
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _AboutRow(
                                  label: 'App',
                                  value: 'MySettings',
                                  theme: theme,
                                  colorScheme: colorScheme,
                                ),
                                const SizedBox(height: 8),
                                _AboutRow(
                                  label: 'College',
                                  value: "St. Xavier's College (Autonomous), Mumbai",
                                  theme: theme,
                                  colorScheme: colorScheme,
                                ),
                                const SizedBox(height: 8),
                                _AboutRow(
                                  label: 'Subject',
                                  value: 'Mobile Application Development',
                                  theme: theme,
                                  colorScheme: colorScheme,
                                ),
                                const SizedBox(height: 8),
                                _AboutRow(
                                  label: 'Topic',
                                  value: 'Local Data Storage with SharedPreferences',
                                  theme: theme,
                                  colorScheme: colorScheme,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'Changes are saved automatically with SharedPreferences. '
                        'Passwords are never stored.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                        textAlign: TextAlign.center,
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

class _AboutRow extends StatelessWidget {
  const _AboutRow({
    required this.label,
    required this.value,
    required this.theme,
    required this.colorScheme,
  });

  final String label;
  final String value;
  final ThemeData theme;
  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        style: theme.textTheme.bodyMedium?.copyWith(
          color: colorScheme.onSurface,
        ),
        children: [
          TextSpan(
            text: '$label: ',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          TextSpan(text: value),
        ],
      ),
    );
  }
}
