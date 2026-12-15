import 'package:flutter/material.dart';

import '../../app/mon_routes.dart';
import '../../core/design/mon_tokens.dart';
import '../../core/l10n/mon_strings.dart';
import '../../core/widgets/mon_card.dart';
import '../../core/widgets/mon_page.dart';

enum _FeedFilter { all, friends, circles }

/// HOME-01: shell and empty state only. No sample private data.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  _FeedFilter _filter = _FeedFilter.all;

  @override
  Widget build(BuildContext context) {
    final labels = {
      _FeedFilter.all: Copy.all,
      _FeedFilter.friends: Copy.friends,
      _FeedFilter.circles: Copy.circlesFilter,
    };
    final theme = Theme.of(context);
    return MonPage(
      eyebrow: 'MON.',
      title: context.t(Copy.homeTitle),
      subtitle: context.t(Copy.homeSubtitle),
      children: [
        Wrap(
          spacing: MonSpace.sm,
          runSpacing: MonSpace.sm,
          children: [
            for (final entry in labels.entries)
              ChoiceChip(
                key: ValueKey('filter-${entry.key.name}'),
                label: Text(context.t(entry.value)),
                selected: _filter == entry.key,
                onSelected: (_) => setState(() => _filter = entry.key),
              ),
          ],
        ),
        const SizedBox(height: MonSpace.md),
        MonEmptyCard(
          icon: Icons.photo_outlined,
          title: context.t(Copy.emptyHome),
          description: context.t(Copy.emptyHomeBody),
          action: FilledButton.icon(
            key: const ValueKey('home-camera'),
            icon: const Icon(Icons.photo_camera_outlined),
            label: Text(context.t(Copy.cameraAction)),
            onPressed: () => Navigator.of(context).pushNamed<void>(
              MonRoutes.camera,
            ),
          ),
        ),
        const SizedBox(height: MonSpace.lg),
        Text(
          context.t(Copy.preview),
          style: theme.textTheme.labelLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: MonSpace.xs),
        Text(
          context.t(Copy.previewBody),
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
