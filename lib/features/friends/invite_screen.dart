import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/l10n/friend_copy.dart';
import 'friends.dart';

class InviteScreen extends StatelessWidget {
  const InviteScreen({super.key, required this.me});
  final Peer me;

  Future<void> _share(BuildContext context, {required bool copy}) async {
    try {
      if (!copy) {
        final box = context.findRenderObject()! as RenderBox;
        await SharePlus.instance.share(
          ShareParams(
            text: me.link,
            sharePositionOrigin: box.localToGlobal(Offset.zero) & box.size,
          ),
        );
        return;
      }
      await Clipboard.setData(ClipboardData(text: me.link));
      if (context.mounted)
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(context.social(Social.copied))));
    } catch (_) {
      if (context.mounted)
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(context.social(Social.offline))));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(context.social(Social.qr))),
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 380),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 16,
              children: [
                Text(
                  '@${me.username}',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: QrImageView(
                    data: me.link,
                    size: 240,
                    semanticsLabel: context.social(Social.qr),
                  ),
                ),
                Text(
                  context.social(Social.inviteHint),
                  textAlign: TextAlign.center,
                ),
                SelectableText(me.link, textAlign: TextAlign.center),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 10,
                  runSpacing: 8,
                  children: [
                    FilledButton.icon(
                      onPressed: () => _share(context, copy: false),
                      icon: const Icon(Icons.share_outlined),
                      label: Text(context.social(Social.share)),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => _share(context, copy: true),
                      icon: const Icon(Icons.copy),
                      label: Text(context.social(Social.copy)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  bool completed = false;
  bool invalid = false;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(context.social(Social.scan))),
    body: SafeArea(
      child: Column(
        children: [
          Expanded(
            child: MobileScanner(
              errorBuilder: (context, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(context.social(Social.cameraError)),
                ),
              ),
              onDetect: (capture) {
                if (!mounted || completed || capture.barcodes.isEmpty) return;
                final raw = capture.barcodes.first.rawValue ?? '';
                final invite = Peer.invite(raw);
                if (invite == null) {
                  if (!invalid) setState(() => invalid = true);
                  return;
                }
                completed = true;
                Navigator.of(context).pop(invite.link);
              },
            ),
          ),
          if (invalid)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(context.social(Social.invalid)),
            ),
        ],
      ),
    ),
  );
}
