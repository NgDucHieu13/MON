import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart' show DragStartBehavior;
import 'package:material_ui/material_ui.dart';

import '../../core/design/mon_tokens.dart';
import '../../core/l10n/editor_copy.dart';
import '../camera/photo_source.dart';
import 'editor_model.dart';

const _colors = {
  EditorCopy.white: Colors.white,
  EditorCopy.black: Colors.black,
  EditorCopy.violet: MonColors.primary,
  EditorCopy.mint: MonColors.mint,
  EditorCopy.yellow: Color(0xffffd348),
  EditorCopy.red: Color(0xffff5353),
  EditorCopy.blue: Color(0xff52a4ff),
};
const _stickers = {
  EditorCopy.heart: Icons.favorite_rounded,
  EditorCopy.star: Icons.star_rounded,
  EditorCopy.flower: Icons.local_florist_rounded,
  EditorCopy.smile: Icons.emoji_emotions_rounded,
  EditorCopy.sun: Icons.wb_sunny_rounded,
  EditorCopy.moon: Icons.nightlight_round,
};

class EditorScreen extends StatefulWidget {
  const EditorScreen({super.key, required this.draft});
  final PhotoDraft draft;
  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen> {
  ui.Image? image;
  late EditHistory history;
  EditorCopy tool = EditorCopy.draw;
  Color color = Colors.white;
  double thickness = 1.4;
  bool failed = false, exporting = false;
  Rect? crop;
  int? corner;
  List<Offset>? points;
  int? moving;
  Offset? grab;
  Scene? transient;
  Scene get scene => history.current;
  double get unit => scene.size.shortestSide / 100;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final codec = await ui.instantiateImageCodec(widget.draft.bytes);
      try {
        final decoded = (await codec.getNextFrame()).image;
        if (!mounted) {
          decoded.dispose();
          return;
        }
        history = EditHistory(
          Size(decoded.width.toDouble(), decoded.height.toDouble()),
        );
        setState(() => image = decoded);
      } finally {
        codec.dispose();
      }
    } catch (_) {
      if (mounted) setState(() => failed = true);
    }
  }

  @override
  void dispose() {
    image?.dispose();
    super.dispose();
  }

  Future<void> _apply() async {
    if (exporting || image == null) return;
    if (crop != null) {
      setState(() {
        history.commit(scene.crop(crop!));
        crop = null;
        tool = EditorCopy.draw;
      });
      return;
    }
    if (!history.canUndo) {
      Navigator.pop(context);
      return;
    }
    setState(() => exporting = true);
    try {
      final result = await scene.export(
        image!,
        fromGallery: widget.draft.fromGallery,
      );
      if (mounted) Navigator.pop(context, result);
    } catch (_) {
      if (!mounted) return;
      setState(() => exporting = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.ed(EditorCopy.failure))));
    }
  }

  Future<void> _back() async {
    if (exporting) return;
    if (crop != null) {
      setState(() {
        crop = null;
        tool = EditorCopy.draw;
      });
      return;
    }
    if (image == null || !history.canUndo) {
      Navigator.pop(context);
      return;
    }
    final leave = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(ctx.ed(EditorCopy.discard)),
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(ctx.ed(EditorCopy.stay)),
          ),
          FilledButton(
            key: const ValueKey('edit-discard'),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(ctx.ed(EditorCopy.leave)),
          ),
        ],
      ),
    );
    if (mounted && leave == true) Navigator.pop(context);
  }

  Future<void> _text() async {
    var value = '';
    final label = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        scrollable: true,
        title: Text(ctx.ed(EditorCopy.add)),
        content: TextField(
          key: const ValueKey('editor-text'),
          autofocus: true,
          maxLength: 60,
          textInputAction: TextInputAction.done,
          onChanged: (s) => value = s,
          onSubmitted: (s) => Navigator.pop(ctx, s),
        ),
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(ctx.ed(EditorCopy.cancel)),
          ),
          FilledButton(
            key: const ValueKey('add-label'),
            onPressed: () => Navigator.pop(ctx, value),
            child: Text(ctx.ed(EditorCopy.add)),
          ),
        ],
      ),
    );
    if (mounted && label != null && label.trim().isNotEmpty)
      _addLabel(label.trim());
  }

  void _addLabel(String text, [IconData? icon]) {
    setState(
      () => history.commit(
        scene.add(
          LabelMark(
            text,
            scene.bounds.center,
            unit * (icon == null ? 7 : 18),
            color,
            scene.turns,
            scene.size.width * .9,
            icon: icon,
          ),
        ),
      ),
    );
  }

  void _select(EditorCopy next) {
    setState(() {
      if (next == EditorCopy.rotate) {
        history.commit(scene.rotate());
        return;
      }
      tool = next;
      if (next == EditorCopy.crop) {
        crop = (Offset.zero & scene.size).deflate(unit * 8);
      }
    });
    if (next == EditorCopy.text) _text();
  }

  void _begin(Offset p, double scale) {
    if (crop != null) {
      final handles = [
        crop!.topLeft,
        crop!.topRight,
        crop!.bottomRight,
        crop!.bottomLeft,
      ];
      final near = handles.indexWhere((h) => (h - p).distance < 30 / scale);
      corner = near < 0 ? null : near;
      grab = p;
    } else if (tool == EditorCopy.draw) {
      points = [scene.source(p)];
    } else {
      moving = scene.labelAt(scene.source(p));
      if (moving != null)
        grab = scene.source(p) - (scene.layers[moving!] as LabelMark).center;
    }
  }

  void _drag(Offset p) {
    final size = scene.size;
    p = Offset(p.dx.clamp(0.0, size.width), p.dy.clamp(0.0, size.height));
    setState(() {
      if (crop != null && grab != null) {
        final r = crop!;
        if (corner == null) {
          final delta = p - grab!;
          crop = r.shift(
            Offset(
              delta.dx.clamp(-r.left, size.width - r.right),
              delta.dy.clamp(-r.top, size.height - r.bottom),
            ),
          );
          grab = p;
        } else {
          final min = unit * 12;
          final left = corner == 0 || corner == 3;
          final top = corner == 0 || corner == 1;
          crop = Rect.fromLTRB(
            left ? math.min(p.dx, r.right - min) : r.left,
            top ? math.min(p.dy, r.bottom - min) : r.top,
            left ? r.right : math.max(p.dx, r.left + min),
            top ? r.bottom : math.max(p.dy, r.top + min),
          );
        }
      } else if (points != null) {
        final next = scene.source(p);
        if ((next - points!.last).distance > unit * .05) points!.add(next);
        transient = scene.add(InkMark(points!, thickness * unit, color));
      } else if (moving != null) {
        final target = scene.source(p) - grab!;
        transient = scene.move(
          moving!,
          scene.bounds.contains(target) ? target : scene.source(p),
        );
      }
    });
  }

  void _end({bool cancel = false}) {
    setState(() {
      if (!cancel && transient != null) history.commit(transient!);
      transient = null;
      moving = null;
      points = null;
      grab = null;
      corner = null;
    });
  }

  Widget _canvas() => LayoutBuilder(
    builder: (context, box) {
      final scale = math.min(
        box.maxWidth / scene.size.width,
        box.maxHeight / scene.size.height,
      );
      if (scale <= 0) return const SizedBox.shrink();
      return Center(
        child: GestureDetector(
          key: const ValueKey('edit-canvas'),
          behavior: HitTestBehavior.opaque,
          onPanStart: (d) => _begin(d.localPosition / scale, scale),
          dragStartBehavior: DragStartBehavior.down,
          onPanUpdate: (d) => _drag(d.localPosition / scale),
          onPanEnd: (_) => _end(),
          onPanCancel: () => _end(cancel: true),
          onTapUp: (d) {
            if (tool == EditorCopy.draw && crop == null) {
              setState(
                () => history.commit(
                  scene.add(
                    InkMark(
                      [scene.source(d.localPosition / scale)],
                      thickness * unit,
                      color,
                    ),
                  ),
                ),
              );
            }
          },
          child: CustomPaint(
            size: scene.size * scale,
            painter: _ScenePainter(image!, transient ?? scene, scale, crop),
          ),
        ),
      );
    },
  );

  Widget _icon(
    String id,
    EditorCopy label,
    IconData icon,
    VoidCallback? onTap, {
    bool selected = false,
  }) => IconButton(
    key: ValueKey(id),
    tooltip: context.ed(label),
    color: selected ? MonColors.primary : Colors.white,
    disabledColor: Colors.white30,
    onPressed: onTap,
    icon: Icon(icon),
  );

  Widget _strip(List<Widget> children) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(mainAxisSize: MainAxisSize.min, children: children),
  );

  Widget _tools() {
    if (crop != null)
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            context.ed(EditorCopy.cropHint),
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white),
          ),
          TextButton(
            onPressed: _back,
            child: Text(context.ed(EditorCopy.cancel)),
          ),
        ],
      );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (tool == EditorCopy.draw)
          Slider(
            min: .4,
            max: 5,
            value: thickness,
            label: context.ed(EditorCopy.size),
            onChanged: (v) => setState(() => thickness = v),
          ),
        if (tool == EditorCopy.stickers)
          _strip([
            for (final item in _stickers.entries)
              _icon(
                'sticker-${item.key.name}',
                item.key,
                item.value,
                () => _addLabel('', item.value),
              ),
          ]),
        if (tool != EditorCopy.draw)
          Text(
            context.ed(EditorCopy.move),
            textAlign: TextAlign.center,
            style: const TextStyle(color: MonColors.darkMuted),
          ),
        _strip([
          for (final item in _colors.entries)
            IconButton(
              key: ValueKey('color-${item.key.name}'),
              tooltip: context.ed(item.key),
              onPressed: () => setState(() => color = item.value),
              isSelected: item.value == color,
              icon: Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: item.value,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white54),
                ),
                child: item.value == color
                    ? Icon(
                        Icons.check,
                        size: 18,
                        color: color == Colors.black
                            ? Colors.white
                            : Colors.black,
                      )
                    : null,
              ),
            ),
        ]),
        _strip([
          for (final entry in const {
            EditorCopy.crop: Icons.crop,
            EditorCopy.rotate: Icons.rotate_right_rounded,
            EditorCopy.draw: Icons.gesture_rounded,
            EditorCopy.text: Icons.title_rounded,
            EditorCopy.stickers: Icons.emoji_emotions_outlined,
          }.entries)
            _icon(
              'tool-${entry.key.name}',
              entry.key,
              entry.value,
              () => _select(entry.key),
              selected: tool == entry.key,
            ),
        ]),
      ],
    );
  }

  @override
  Widget build(BuildContext context) => PopScope<PhotoDraft>(
    canPop: !exporting && (image == null || (!history.canUndo && crop == null)),
    onPopInvokedWithResult: (popped, _) {
      if (!popped) _back();
    },
    child: Scaffold(
      backgroundColor: MonColors.darkBackground,
      body: SafeArea(
        child: Column(
          children: [
            Row(
              children: [
                BackButton(color: Colors.white, onPressed: _back),
                if (image != null) ...[
                  _icon(
                    'edit-undo',
                    EditorCopy.undo,
                    Icons.undo,
                    !exporting && crop == null && history.canUndo
                        ? () => setState(history.undo)
                        : null,
                  ),
                  _icon(
                    'edit-redo',
                    EditorCopy.redo,
                    Icons.redo,
                    !exporting && crop == null && history.canRedo
                        ? () => setState(history.redo)
                        : null,
                  ),
                ],
                const Spacer(),
                Flexible(
                  flex: 3,
                  child: FilledButton(
                    key: const ValueKey('apply-edit'),
                    onPressed: exporting || image == null ? null : _apply,
                    child: Text(context.ed(EditorCopy.apply)),
                  ),
                ),
                const SizedBox(width: 8),
              ],
            ),
            Expanded(
              child: image != null
                  ? _canvas()
                  : Center(
                      child: failed
                          ? Text(
                              context.ed(EditorCopy.failure),
                              style: const TextStyle(color: Colors.white),
                            )
                          : const CircularProgressIndicator(),
                    ),
            ),
            if (exporting) const LinearProgressIndicator(),
            if (image != null)
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.sizeOf(context).height * .43,
                ),
                child: SingleChildScrollView(
                  child: IgnorePointer(ignoring: exporting, child: _tools()),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

class _ScenePainter extends CustomPainter {
  const _ScenePainter(this.image, this.scene, this.scale, this.crop);
  final ui.Image image;
  final Scene scene;
  final double scale;
  final Rect? crop;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(scale);
    scene.paint(canvas, image);
    canvas.restore();
    if (crop == null) return;
    final r = Rect.fromPoints(crop!.topLeft * scale, crop!.bottomRight * scale);
    final mask = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Offset.zero & size)
      ..addRect(r);
    canvas.drawPath(mask, Paint()..color = Colors.black54);
    canvas.drawRect(
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = Colors.white,
    );
    final grid = Paint()..color = Colors.white54;
    for (final t in [1 / 3, 2 / 3]) {
      canvas.drawLine(
        r.topLeft + Offset(r.width * t, 0),
        r.bottomLeft + Offset(r.width * t, 0),
        grid,
      );
      canvas.drawLine(
        r.topLeft + Offset(0, r.height * t),
        r.topRight + Offset(0, r.height * t),
        grid,
      );
    }
    for (final p in [r.topLeft, r.topRight, r.bottomLeft, r.bottomRight]) {
      canvas.drawCircle(p, 7, Paint()..color = MonColors.primary);
    }
  }

  @override
  bool shouldRepaint(_ScenePainter old) =>
      old.scene != scene ||
      old.scale != scale ||
      old.crop != crop ||
      old.image != image;
}
