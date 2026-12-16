import 'dart:async';

import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:material_ui/material_ui.dart';

import '../../core/design/mon_tokens.dart';
import '../../core/l10n/camera_copy.dart';
import '../../core/l10n/editor_copy.dart';
import '../../core/l10n/mon_strings.dart';
import '../../core/widgets/moment_photo.dart';
import '../editor/editor_screen.dart';

import 'capture_session.dart';
import 'draft_image.dart';
import 'photo_source.dart';

class CameraGateway extends StatefulWidget {
  const CameraGateway({
    super.key,
    this.initial,
    this.source,
    this.demo = false,
  });
  final bool demo;
  final PhotoDraft? initial;
  final PhotoSource? source;

  @override
  State<CameraGateway> createState() => _CameraGatewayState();
}

class _CameraGatewayState extends State<CameraGateway>
    with WidgetsBindingObserver {
  late final CaptureSession camera;

  @override
  void initState() {
    super.initState();
    camera = CaptureSession(
      widget.source ?? NativePhotoSource(),
      review: widget.initial,
    );
    WidgetsBinding.instance.addObserver(this);
    if (widget.initial == null) unawaited(camera.start());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    camera.setActive(state == AppLifecycleState.resumed);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    camera.dispose();
    super.dispose();
  }

  Widget icon(
    String id,
    CameraCopy label,
    IconData symbol,
    VoidCallback? action, {
    bool active = false,
  }) {
    return IconButton(
      key: ValueKey(id),
      tooltip: context.cam(label),
      onPressed: camera.canAct ? action : null,
      style: IconButton.styleFrom(
        minimumSize: const Size.square(50),
        foregroundColor: active ? MonColors.cameraBackground : MonColors.white,
        backgroundColor: active
            ? const Color(0xffbce4ff)
            : id == 'camera-flash'
            ? Colors.transparent
            : const Color(0xff1d2633),
        disabledForegroundColor: Colors.white38,
      ),
      icon: Icon(symbol, size: 26),
    );
  }

  Widget get header {
    final review = camera.review != null;
    final canFlash = camera.live && camera.lens!.canFlash;
    return Row(
      children: [
        const CloseButton(key: ValueKey('camera-close'), color: Colors.white),
        Expanded(
          child: !review && camera.live
              ? const SizedBox()
              : Text(
                  review
                      ? context.cam(CameraCopy.review)
                      : context.t(Copy.cameraTitle),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 17,
                    color: Colors.white,
                  ),
                ),
        ),
        if (!review && canFlash)
          icon(
            'camera-flash',
            camera.flashOn ? CameraCopy.flashOff : CameraCopy.flashOn,
            camera.flashOn ? Icons.flash_on_rounded : Icons.flash_off_rounded,
            camera.toggleFlash,
            active: camera.flashOn,
          )
        else
          const SizedBox(width: 48),
      ],
    );
  }

  Widget blocked(PhotoIssue issue) {
    final permission =
        issue == PhotoIssue.denied || issue == PhotoIssue.restricted;
    final label = permission
        ? CameraCopy.noPermission
        : issue == PhotoIssue.unavailable
        ? CameraCopy.noCamera
        : CameraCopy.error;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 14,
          children: [
            Icon(
              permission ? Icons.lock_outline : Icons.no_photography_outlined,
              color: MonColors.primary,
              size: 46,
            ),
            Text(
              context.cam(label),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            Text(
              context.photoError(issue),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 15,
                height: 1.45,
                color: MonColors.darkMuted,
              ),
            ),
            FilledButton.icon(
              key: const ValueKey('fallback-gallery'),
              icon: const Icon(Icons.photo_library_outlined),
              onPressed: camera.canAct ? camera.gallery : null,
              label: Text(context.cam(CameraCopy.gallery)),
            ),
            if (issue == PhotoIssue.denied)
              FilledButton(
                key: const ValueKey('camera-settings'),
                onPressed: camera.canAct ? camera.settings : null,
                child: Text(context.cam(CameraCopy.settings)),
              ),
            if (issue != PhotoIssue.restricted)
              TextButton(
                key: const ValueKey('camera-retry'),
                onPressed: camera.canAct ? camera.start : null,
                child: Text(
                  context.cam(CameraCopy.retry),
                  style: const TextStyle(color: MonColors.primary),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget get finder {
    final shot = camera.review;
    Widget content;
    if (shot != null) {
      content = InteractiveViewer(
        maxScale: 4,
        child: SizedBox.expand(child: DraftImage(shot, key: ObjectKey(shot))),
      );
    } else if (camera.live) {
      content = camera.source.preview();
    } else if (camera.problem != null) {
      content = blocked(camera.problem!);
    } else {
      content = const SizedBox.shrink();
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(26),
      child: ColoredBox(
        color: const Color(0xff111c2a),
        child: Stack(
          fit: StackFit.expand,
          children: [
            content,
            if (camera.busy)
              const Center(
                child: CircularProgressIndicator(color: MonColors.primary),
              ),
          ],
        ),
      ),
    );
  }

  Widget get controls {
    final ready = camera.live && camera.canAct;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          if (widget.demo)
            IconButton(
              key: const ValueKey('camera-gallery'),
              tooltip: context.cam(CameraCopy.gallery),
              padding: EdgeInsets.zero,
              onPressed: camera.canAct ? camera.gallery : null,
              icon: const SizedBox.square(
                dimension: 50,
                child: MomentPhoto(Shot.smile, radius: 12),
              ),
            )
          else
            icon(
              'camera-gallery',
              CameraCopy.gallery,
              Icons.photo_library_outlined,
              camera.gallery,
            ),
          Semantics(
            button: true,
            enabled: ready,
            label: context.cam(CameraCopy.capture),
            child: SizedBox.square(
              dimension: 68,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: ready ? const Color(0xffbce4ff) : Colors.white24,
                    width: 3,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(6),
                  child: Material(
                    color: ready ? Colors.white : Colors.white24,
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      key: const ValueKey('camera-shutter'),
                      onTap: ready ? camera.capture : null,
                    ),
                  ),
                ),
              ),
            ),
          ),
          icon(
            'camera-flip',
            CameraCopy.flip,
            Icons.cached_rounded,
            ready && camera.lens!.canSwitch ? camera.switchLens : null,
          ),
        ],
      ),
    );
  }

  Widget reviewActions(PhotoDraft shot) {
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 12,
      runSpacing: 8,
      children: [
        OutlinedButton(
          key: const ValueKey('camera-retake'),
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.white,
            side: const BorderSide(color: Colors.white54),
          ),
          onPressed: !camera.canAct
              ? null
              : shot.fromGallery
              ? camera.gallery
              : camera.retake,
          child: Text(
            context.cam(
              shot.fromGallery ? CameraCopy.other : CameraCopy.retake,
            ),
          ),
        ),
        OutlinedButton.icon(
          key: const ValueKey('camera-edit'),
          style: OutlinedButton.styleFrom(foregroundColor: MonColors.primary),
          icon: const Icon(Icons.tune_rounded),
          label: Text(context.ed(EditorCopy.edit)),
          onPressed: !camera.canAct
              ? null
              : () async {
                  final result = await Navigator.of(context).push<PhotoDraft>(
                    MaterialPageRoute<PhotoDraft>(
                      builder: (_) => EditorScreen(draft: shot),
                    ),
                  );
                  if (mounted && result != null)
                    setState(() => camera.review = result);
                },
        ),
        FilledButton.icon(
          key: const ValueKey('camera-use'),
          icon: const Icon(Icons.check_rounded),
          onPressed: camera.canAct
              ? () => Navigator.of(context).pop(shot)
              : null,
          label: Text(context.cam(CameraCopy.use)),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: camera,
    builder: (context, _) {
      final shot = camera.review;
      final error = camera.notice;
      final tall = MediaQuery.sizeOf(context).height > 730;
      final live = shot == null && camera.live;
      return AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Scaffold(
          backgroundColor: MonColors.cameraBackground,
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 850),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  child: Column(
                    children: [
                      header,
                      SizedBox(height: tall ? 18 : 6),
                      Expanded(
                        child: live
                            ? Center(
                                child: AspectRatio(
                                  aspectRatio: .765,
                                  child: finder,
                                ),
                              )
                            : finder,
                      ),
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          maxHeight: MediaQuery.sizeOf(context).height * .4,
                        ),
                        child: SingleChildScrollView(
                          padding: EdgeInsets.only(
                            top: live && tall ? 22 : 10,
                            bottom: live && tall ? 92 : 10,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            spacing: 10,
                            children: [
                              if (error != null) ...[
                                Semantics(
                                  liveRegion: true,
                                  child: Text(
                                    context.photoError(error),
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      color: Color(0xffffc3b6),
                                    ),
                                  ),
                                ),
                                if (error == PhotoIssue.galleryDenied)
                                  TextButton(
                                    key: const ValueKey('gallery-settings'),
                                    onPressed: camera.settings,
                                    child: Text(
                                      context.cam(CameraCopy.settings),
                                      style: const TextStyle(
                                        color: MonColors.primary,
                                      ),
                                    ),
                                  ),
                              ],
                              if (shot == null)
                                controls
                              else ...[
                                Text(
                                  context.cam(CameraCopy.temporary),
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: MonColors.darkMuted,
                                  ),
                                ),
                                reviewActions(shot),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}
