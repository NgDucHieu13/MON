import 'package:material_ui/material_ui.dart';

import '../../core/design/mon_tokens.dart';
import '../../core/l10n/mon_strings.dart';
import '../../core/widgets/mon_card.dart';
import '../../core/widgets/mon_page.dart';
import '../../core/widgets/v2.dart';
import '../camera/draft_card.dart';
import '../camera/photo_source.dart';

import 'demo_feed.dart';

enum _FeedFilter { all, friends, circles }

/// The sample feed is restricted to the offline build.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.draft,
    required this.demo,
    required this.openCamera,
    required this.reviewDraft,
    required this.removeDraft,
  });
  final bool demo;
  final PhotoDraft? draft;
  final VoidCallback openCamera;
  final VoidCallback reviewDraft;
  final VoidCallback removeDraft;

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
    if (widget.demo)
      return V2Page(
        padding: 8,
        children: [
          if (widget.draft != null) ...[
            DraftCard(
              draft: widget.draft!,
              open: widget.reviewDraft,
              remove: widget.removeDraft,
            ),
            const SizedBox(height: 12),
          ],
          const DemoFeed(key: ValueKey('demo-feed')),
        ],
      );
    return MonPage(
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
        if (widget.draft != null) ...[
          DraftCard(
            draft: widget.draft!,
            open: widget.reviewDraft,
            remove: widget.removeDraft,
          ),
          const SizedBox(height: MonSpace.md),
        ],
        MonEmptyCard(
          icon: Icons.photo_outlined,
          title: context.t(Copy.emptyHome),
          description: context.t(Copy.emptyHomeBody),
          action: FilledButton.icon(
            key: const ValueKey('home-camera'),
            icon: const Icon(Icons.photo_camera_outlined),
            label: Text(context.t(Copy.cameraAction)),
            onPressed: widget.openCamera,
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
