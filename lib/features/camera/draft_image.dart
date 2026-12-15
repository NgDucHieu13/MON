import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../core/l10n/camera_copy.dart';
import 'photo_source.dart';

class DraftImage extends StatefulWidget {
  const DraftImage(this.draft, {super.key, this.fit = BoxFit.contain});
  final PhotoDraft draft;
  final BoxFit fit;

  @override
  State<DraftImage> createState() => _DraftImageState();
}

class _DraftImageState extends State<DraftImage> {
  @override
  void didUpdateWidget(DraftImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.draft != widget.draft) {
      unawaited(MemoryImage(oldWidget.draft.bytes).evict());
    }
  }

  @override
  void dispose() {
    unawaited(MemoryImage(widget.draft.bytes).evict());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Image.memory(
    widget.draft.bytes,
    fit: widget.fit,
    semanticLabel: context.cam(CameraCopy.draft),
    errorBuilder: (context, _, _) =>
        Center(child: Text(context.cam(CameraCopy.invalid))),
  );
}
