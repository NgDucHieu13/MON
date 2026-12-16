import 'package:material_ui/material_ui.dart';

import '../../core/l10n/camera_copy.dart';
import '../../core/l10n/mon_strings.dart';
import '../../core/widgets/mon_card.dart';
import 'draft_image.dart';
import 'photo_source.dart';

class DraftCard extends StatelessWidget {
  const DraftCard({
    super.key,
    required this.draft,
    required this.open,
    required this.remove,
  });
  final PhotoDraft draft;
  final VoidCallback open;
  final VoidCallback remove;

  Future<void> _discard(BuildContext context) async {
    final discard = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(ctx.cam(CameraCopy.confirm)),
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(ctx.cam(CameraCopy.keep)),
          ),
          FilledButton(
            key: const ValueKey('confirm-remove-draft'),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(ctx.cam(CameraCopy.remove)),
          ),
        ],
      ),
    );
    if (discard == true && context.mounted) remove();
  }

  @override
  Widget build(BuildContext context) => MonCard(
    padding: const EdgeInsets.all(16),
    color: Theme.of(context).colorScheme.secondaryContainer,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        Row(
          children: [
            const Icon(Icons.lock_outline_rounded, size: 18),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                context.cam(CameraCopy.draft),
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            IconButton(
              key: const ValueKey('remove-draft'),
              onPressed: () => _discard(context),
              tooltip: context.cam(CameraCopy.remove),
              icon: const Icon(Icons.delete_outline_rounded),
            ),
          ],
        ),
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: SizedBox(
            height: 190,
            child: ColoredBox(color: Colors.black, child: DraftImage(draft)),
          ),
        ),
        Text(context.cam(CameraCopy.temporary)),
        OutlinedButton.icon(
          key: const ValueKey('open-draft'),
          onPressed: open,
          icon: const Icon(Icons.fullscreen),
          label: Text(context.cam(CameraCopy.review)),
        ),
        Text(
          context.t(Copy.privateLabel),
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    ),
  );
}
