import 'package:material_ui/material_ui.dart';

import '../design/mon_tokens.dart';

class MonCard extends StatelessWidget {
  const MonCard({
    super.key,
    required this.child,
    this.color,
    this.padding = const EdgeInsets.all(MonSpace.lg),
  });

  final Widget child;
  final Color? color;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color ?? scheme.surface,
        borderRadius: BorderRadius.circular(MonRadius.lg),
        border: Border.all(color: scheme.outline),
      ),
      child: Padding(padding: padding, child: child),
    );
  }
}

class MonEmptyCard extends StatelessWidget {
  const MonEmptyCard({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    this.action,
  });

  final IconData icon;
  final String title;
  final String description;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return MonCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              borderRadius: BorderRadius.circular(MonRadius.lg),
            ),
            child: Icon(icon, size: 34, color: scheme.onPrimaryContainer),
          ),
          const SizedBox(height: MonSpace.lg),
          Text(title, style: theme.textTheme.titleLarge),
          const SizedBox(height: MonSpace.sm),
          Text(
            description,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          if (action != null) ...[
            const SizedBox(height: MonSpace.lg),
            SizedBox(width: double.infinity, child: action!),
          ],
        ],
      ),
    );
  }
}
