import 'package:material_ui/material_ui.dart';

import '../design/mon_tokens.dart';

/// Responsive content surface; navigation is owned by the shell.
class MonPage extends StatelessWidget {
  const MonPage({
    super.key,
    required this.title,
    required this.subtitle,
    required this.children,
    this.eyebrow,
  });

  final String title;
  final String subtitle;
  final Widget? eyebrow;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          MonSpace.page,
          MonSpace.lg,
          MonSpace.page,
          MonSpace.lg,
        ),
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: MonSpace.maxContentWidth,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (eyebrow != null) ...[
                  DefaultTextStyle.merge(
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: theme.brightness == Brightness.dark
                          ? MonColors.primary
                          : MonColors.accent,
                    ),
                    child: eyebrow!,
                  ),
                  const SizedBox(height: MonSpace.sm),
                ],
                Semantics(
                  header: true,
                  child: Text(title, style: theme.textTheme.headlineLarge),
                ),
                const SizedBox(height: MonSpace.sm),
                Text(
                  subtitle,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: MonSpace.xl),
                ...children,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
