import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../camera/photo_source.dart';

/// Coordinates of every layer are relative to the original bitmap. Changing
/// the viewport leaves the pixels and earlier edits available to undo.
class Scene {
  const Scene(this.bounds, {this.turns = 0, this.layers = const []});
  final Rect bounds;
  final int turns;
  final List<Mark> layers;

  Size get size => turns.isEven ? bounds.size : bounds.size.flipped;

  Offset source(Offset p) {
    final w = bounds.width;
    final h = bounds.height;
    return bounds.topLeft +
        switch (turns) {
          1 => Offset(p.dy, h - p.dx),
          2 => Offset(w - p.dx, h - p.dy),
          3 => Offset(w - p.dy, p.dx),
          _ => p,
        };
  }

  Scene rotate() => Scene(bounds, turns: (turns + 1) % 4, layers: layers);

  Scene crop(Rect area) {
    final rect = Rect.fromPoints(
      source(area.topLeft),
      source(area.bottomRight),
    ).intersect(bounds);
    final rounded = Rect.fromLTRB(
      rect.left.roundToDouble(),
      rect.top.roundToDouble(),
      rect.right.roundToDouble(),
      rect.bottom.roundToDouble(),
    );
    if (rounded.isEmpty || rounded == bounds) return this;
    return Scene(rounded, turns: turns, layers: layers);
  }

  Scene add(Mark layer) => Scene(
    bounds,
    turns: turns,
    layers: List.unmodifiable([...layers, layer]),
  );

  Scene move(int index, Offset position) {
    final layer = layers[index] as LabelMark;
    final updated = [...layers]..[index] = layer.at(position);
    return Scene(bounds, turns: turns, layers: List.unmodifiable(updated));
  }

  int? labelAt(Offset p) {
    for (var i = layers.length - 1; i >= 0; i--) {
      final mark = layers[i];
      if (mark is LabelMark && mark.hit(p)) return i;
    }
    return null;
  }

  void paint(Canvas canvas, ui.Image image) {
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.translate(size.width / 2, size.height / 2);
    canvas.rotate(turns * math.pi / 2);
    canvas.translate(-bounds.center.dx, -bounds.center.dy);
    canvas.drawImage(
      image,
      Offset.zero,
      Paint()..filterQuality = FilterQuality.medium,
    );
    for (final mark in layers) {
      mark.paint(canvas);
    }
    canvas.restore();
  }

  Future<PhotoDraft> export(ui.Image image, {required bool fromGallery}) async {
    final recorder = ui.PictureRecorder();
    paint(Canvas(recorder), image);
    final picture = recorder.endRecording();
    try {
      final result = await picture.toImage(
        size.width.round(),
        size.height.round(),
      );
      try {
        final png = await result.toByteData(format: ui.ImageByteFormat.png);
        if (png == null) throw PhotoIssue.invalid;
        return PhotoDraft(
          png.buffer.asUint8List(png.offsetInBytes, png.lengthInBytes),
          fromGallery: fromGallery,
        );
      } finally {
        result.dispose();
      }
    } finally {
      picture.dispose();
    }
  }
}

sealed class Mark {
  const Mark();
  void paint(Canvas canvas);
}

class InkMark extends Mark {
  InkMark(List<Offset> points, this.width, this.color)
    : points = List.unmodifiable(points);
  final List<Offset> points;
  final double width;
  final Color color;

  @override
  void paint(Canvas canvas) {
    if (points.isEmpty) return;
    final paint = Paint()
      ..color = color
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    if (points.length == 1) {
      canvas.drawCircle(points.first, width / 2, paint);
      return;
    }
    final path = Path()..addPolygon(points, false);
    canvas.drawPath(path, paint..style = PaintingStyle.stroke);
  }
}

class LabelMark extends Mark {
  const LabelMark(
    this.text,
    this.center,
    this.fontSize,
    this.color,
    this.turns,
    this.maxWidth, {
    this.icon,
  });
  final String text;
  final Offset center;
  final double fontSize;
  final Color color;
  final int turns;
  final double maxWidth;
  final IconData? icon;

  LabelMark at(Offset p) =>
      LabelMark(text, p, fontSize, color, turns, maxWidth, icon: icon);

  TextPainter _layout() => TextPainter(
    text: TextSpan(
      text: icon == null ? text : String.fromCharCode(icon!.codePoint),
      style: TextStyle(
        fontFamily: icon?.fontFamily,
        package: icon?.fontPackage,
        color: color,
        fontWeight: icon == null ? FontWeight.bold : FontWeight.normal,
        fontSize: fontSize,
        shadows: [
          Shadow(
            color: Colors.black54,
            blurRadius: fontSize * .1,
            offset: Offset(0, fontSize * .04),
          ),
        ],
      ),
    ),
    textDirection: TextDirection.ltr,
    textAlign: TextAlign.center,
  )..layout(maxWidth: maxWidth);

  bool hit(Offset point) {
    final painter = _layout();
    final rect = Rect.fromCenter(
      center: center,
      width: turns.isEven ? painter.width : painter.height,
      height: turns.isEven ? painter.height : painter.width,
    ).inflate(fontSize * .2);
    painter.dispose();
    return rect.contains(point);
  }

  @override
  void paint(Canvas canvas) {
    final painter = _layout();
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-turns * math.pi / 2);
    painter.paint(canvas, Offset(-painter.width / 2, -painter.height / 2));
    canvas.restore();
    painter.dispose();
  }
}

class EditHistory {
  EditHistory(Size size) : current = Scene(Offset.zero & size);
  Scene current;
  final List<Scene> _past = [];
  final List<Scene> _future = [];
  bool get canUndo => _past.isNotEmpty;
  bool get canRedo => _future.isNotEmpty;

  void commit(Scene next) {
    if (identical(next, current)) return;
    _past.add(current);
    _future.clear();
    current = next;
  }

  void undo() {
    if (!canUndo) return;
    _future.add(current);
    current = _past.removeLast();
  }

  void redo() {
    if (!canRedo) return;
    _past.add(current);
    current = _future.removeLast();
  }
}
