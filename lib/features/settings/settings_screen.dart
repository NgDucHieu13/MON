import 'package:material_ui/material_ui.dart';

import '../../app/mon_settings.dart';
import '../../core/design/mon_tokens.dart';
import '../../core/l10n/mon_strings.dart';
import '../../core/widgets/mon_card.dart';

/// PRO-08/12: live appearance and language controls, stored on this device.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.settings});

  final MonSettings settings;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: settings,
      builder: (context, _) {
        final theme = Theme.of(context);
        return Scaffold(
          appBar: AppBar(title: Text(context.t(Copy.settings))),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(MonSpace.page),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: MonSpace.maxContentWidth,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      MonCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              context.t(Copy.appearance),
                              style: theme.textTheme.titleMedium,
                            ),
                            const SizedBox(height: MonSpace.md),
                            Wrap(
                              spacing: MonSpace.sm,
                              runSpacing: MonSpace.sm,
                              children: [
                                _themeChip(
                                  context,
                                  ThemeMode.system,
                                  Copy.system,
                                ),
                                _themeChip(
                                  context,
                                  ThemeMode.light,
                                  Copy.light,
                                ),
                                _themeChip(context, ThemeMode.dark, Copy.dark),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: MonSpace.md),
                      MonCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              context.t(Copy.language),
                              style: theme.textTheme.titleMedium,
                            ),
                            const SizedBox(height: MonSpace.md),
                            Wrap(
                              spacing: MonSpace.sm,
                              runSpacing: MonSpace.sm,
                              children: [
                                _localeChip(
                                  context,
                                  const Locale('vi'),
                                  Copy.vietnamese,
                                ),
                                _localeChip(
                                  context,
                                  const Locale('en'),
                                  Copy.english,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: MonSpace.lg),
                      Text(
                        context.t(Copy.settingsNote),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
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

  Widget _themeChip(BuildContext context, ThemeMode mode, Copy label) {
    return ChoiceChip(
      key: ValueKey('theme-${mode.name}'),
      label: Text(context.t(label)),
      selected: settings.themeMode == mode,
      onSelected: (_) => settings.setThemeMode(mode),
    );
  }

  Widget _localeChip(BuildContext context, Locale locale, Copy label) {
    return ChoiceChip(
      key: ValueKey('locale-${locale.languageCode}'),
      label: Text(context.t(label)),
      selected: settings.locale == locale,
      onSelected: (_) => settings.setLocale(locale),
    );
  }
}
