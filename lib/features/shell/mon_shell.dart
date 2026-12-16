import 'package:material_ui/material_ui.dart';

import '../../app/mon_routes.dart';
import '../../core/l10n/camera_copy.dart';
import '../../core/widgets/v2.dart';
import '../../demo/demo_accounts.dart';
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
    final demo = widget.session.accounts is DemoAccounts;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Column(
              children: [
                V2Header(
                  onNotifications: () async {
                    final open = await showModalBottomSheet<bool>(
                      context: context,
                      showDragHandle: true,
                      builder: (ctx) => SafeArea(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              ctx.tr('Thông báo', 'Notifications'),
                              style: Theme.of(ctx).textTheme.titleLarge,
                            ),
                            ListTile(
                              leading: const Icon(
                                Icons.person_add_alt_1_rounded,
                              ),
                              title: Text(
                                ctx.tr('Lời mời kết bạn', 'Friend requests'),
                              ),
                              subtitle: Text(
                                ctx.tr(
                                  'Xem lời mời trong Bạn bè',
                                  'View requests in Friends',
                                ),
                              ),
                              trailing: const Icon(Icons.chevron_right),
                              onTap: () => Navigator.pop(ctx, true),
                            ),
                            const SizedBox(height: 16),
                          ],
                        ),
                      ),
                    );
                    if (open == true && context.mounted)
                      Navigator.of(context).pushNamed<void>(
                        MonRoutes.friends,
                        arguments: 'requests',
                      );
                  },
                ),
                Expanded(
                  child: IndexedStack(
                    index: _selected.index,
                    children: [
                      HomeScreen(
                        demo: demo,
                        draft: _draft,
                        openCamera: _openCamera,
                        reviewDraft: () => _openCamera(review: true),
                        removeDraft: () => setState(() => _draft = null),
                      ),
                      CirclesScreen(demo: demo),
                      MemoriesScreen(demo: demo),
                      ProfileScreen(session: widget.session),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: MonBottomBar(
        selected: _selected,
        onSelect: (tab) => setState(() => _selected = tab),
        onCamera: _openCamera,
      ),
    );
  }
}
