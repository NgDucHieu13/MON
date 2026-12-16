import 'package:material_ui/material_ui.dart';

import '../../app/mon_routes.dart';
import '../../core/l10n/camera_copy.dart';
import '../auth/session.dart';
import '../camera/photo_source.dart';
import '../circles/circles_screen.dart';
import '../home/home_screen.dart';
import '../memories/memories_screen.dart';
import '../profile/profile_screen.dart';
import 'mon_bottom_bar.dart';

/// The four persistent destinations plus a separate camera route.
class MonShell extends StatefulWidget {
  const MonShell({super.key, required this.session});
  final Session session;

  @override
  State<MonShell> createState() => _MonShellState();
}

class _MonShellState extends State<MonShell> {
  MonTab _selected = MonTab.home;
  PhotoDraft? _draft;
  bool _cameraOpen = false;

  Future<void> _openCamera({bool review = false}) async {
    if (_cameraOpen) return;
    _cameraOpen = true;
    // A previous draft confirmation must not cover the next camera's controls.
    ScaffoldMessenger.of(context).removeCurrentSnackBar();
    try {
      final result = await Navigator.of(context).pushNamed<PhotoDraft>(
        MonRoutes.camera,
        arguments: review ? _draft : null,
      );
      if (!mounted || result == null || identical(result, _draft)) return;
      if (_draft != null) {
        final replace = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text(ctx.cam(CameraCopy.replaceTitle)),
            actions: [
              OutlinedButton(
                key: const ValueKey('keep-old'),
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(ctx.cam(CameraCopy.keepOld)),
              ),
              FilledButton(
                key: const ValueKey('replace-draft'),
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(ctx.cam(CameraCopy.replace)),
              ),
            ],
          ),
        );
        if (!mounted || replace != true) return;
      }
      setState(() => _draft = result);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(context.cam(CameraCopy.stored))));
    } finally {
      _cameraOpen = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selected.index,
        children: [
          HomeScreen(
            draft: _draft,
            openCamera: _openCamera,
            reviewDraft: () => _openCamera(review: true),
            removeDraft: () => setState(() => _draft = null),
          ),
          const CirclesScreen(),
          const MemoriesScreen(),
          ProfileScreen(session: widget.session),
        ],
      ),
      bottomNavigationBar: MonBottomBar(
        selected: _selected,
        onSelect: (tab) => setState(() => _selected = tab),
        onCamera: _openCamera,
      ),
    );
  }
}
