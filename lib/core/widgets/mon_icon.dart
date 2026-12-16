import 'package:material_ui/material_ui.dart';

enum Mark { home, people, camera, photos, person, bell, reply, heart }

class MonIcon extends StatelessWidget {
  const MonIcon(
    this.mark, {
    super.key,
    this.color,
    this.active = false,
    this.size = 26,
  });
  final Mark mark;
  final Color? color;
  final bool active;
  final double size;
  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: _MarkPainter(
      mark,
      color ??
          IconTheme.of(context).color ??
          Theme.of(context).colorScheme.onSurface,
      active,
    ),
  );
}

class _MarkPainter extends CustomPainter {
  const _MarkPainter(this.mark, this.color, this.active);
  final Mark mark;
  final Color color;
  final bool active;
  @override
  bool shouldRepaint(_MarkPainter old) =>
      old.mark != mark || old.color != color || old.active != active;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24);
    final line = Paint()
      ..color = color
      ..strokeWidth = 1.45
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final fill = Paint()..color = color;
    final pen = active ? fill : line;
    switch (mark) {
      case Mark.home:
        canvas.drawPath(
          Path()
            ..moveTo(2.5, 10)
            ..lineTo(12, 2.4)
            ..lineTo(21.5, 10)
            ..lineTo(21.5, 20)
            ..quadraticBezierTo(21.5, 21.4, 20, 21.4)
            ..lineTo(15, 21.4)
            ..lineTo(15, 16.4)
            ..quadraticBezierTo(15, 14.6, 13.4, 14.6)
            ..lineTo(10.6, 14.6)
            ..quadraticBezierTo(9, 14.6, 9, 16.4)
            ..lineTo(9, 21.4)
            ..lineTo(4, 21.4)
            ..quadraticBezierTo(2.5, 21.4, 2.5, 20)
            ..close(),
          pen,
        );
      case Mark.people:
        canvas.drawCircle(const Offset(8.6, 7.5), 3.65, pen);
        canvas.drawPath(
          Path()
            ..moveTo(1, 19.4)
            ..cubicTo(1, 11.4, 16.2, 11.4, 16.2, 19.4)
            ..quadraticBezierTo(16.2, 20.5, 15, 20.5)
            ..lineTo(2.2, 20.5)
            ..quadraticBezierTo(1, 20.5, 1, 19.4)
            ..close(),
          pen,
        );
        final second = Path()
          ..moveTo(14.2, 4.5)
          ..cubicTo(20, 1.5, 22.2, 11.4, 15.6, 11);
        if (active)
          second
            ..quadraticBezierTo(16, 7.5, 14.2, 4.5)
            ..close();
        canvas.drawPath(second, pen);
        final side = Path()
          ..moveTo(16, 13.8)
          ..quadraticBezierTo(22.6, 14.2, 23, 19)
          ..quadraticBezierTo(23, 20.5, 21.5, 20.5)
          ..lineTo(19, 20.5);
        if (active)
          side
            ..quadraticBezierTo(19.5, 16.5, 16, 13.8)
            ..close();
        canvas.drawPath(side, pen);
      case Mark.camera:
        line.strokeWidth = 1.65;
        canvas.drawPath(
          Path()
            ..moveTo(5, 6)
            ..lineTo(7, 6)
            ..lineTo(9, 3.2)
            ..lineTo(15, 3.2)
            ..lineTo(17, 6)
            ..lineTo(19, 6)
            ..quadraticBezierTo(22, 6, 22, 9)
            ..lineTo(22, 18)
            ..quadraticBezierTo(22, 21, 19, 21)
            ..lineTo(5, 21)
            ..quadraticBezierTo(2, 21, 2, 18)
            ..lineTo(2, 9)
            ..quadraticBezierTo(2, 6, 5, 6)
            ..close(),
          line,
        );
        canvas.drawCircle(const Offset(12, 13), 4.2, line);
      case Mark.photos:
        canvas.drawPath(
          Path()
            ..moveTo(6, 2.7)
            ..lineTo(18.6, 2.7)
            ..quadraticBezierTo(22, 2.7, 22, 6)
            ..lineTo(22, 17),
          line,
        );
        final box = RRect.fromRectAndRadius(
          const Rect.fromLTRB(2, 5.7, 19.1, 21.4),
          const Radius.circular(2.6),
        );
        canvas.drawRRect(box, pen);
        final detail = active
            ? (Paint()
                ..style = PaintingStyle.stroke
                ..strokeWidth = 1.4
                ..strokeJoin = StrokeJoin.round
                ..color = Colors.white)
            : line;
        canvas.drawPath(
          Path()
            ..moveTo(2, 17)
            ..lineTo(7.1, 12.5)
            ..lineTo(12, 17)
            ..lineTo(15, 14)
            ..lineTo(19, 18),
          detail,
        );
        canvas.drawCircle(
          const Offset(14.3, 9.8),
          1.25,
          active ? (Paint()..color = Colors.white) : fill,
        );
      case Mark.person:
        canvas.drawCircle(const Offset(12, 6.6), 4.2, pen);
        canvas.drawPath(
          Path()
            ..moveTo(3, 20)
            ..cubicTo(3, 11, 21, 11, 21, 20)
            ..quadraticBezierTo(21, 21.5, 19.5, 21.5)
            ..lineTo(4.5, 21.5)
            ..quadraticBezierTo(3, 21.5, 3, 20)
            ..close(),
          pen,
        );
      case Mark.bell:
        line.strokeWidth = 1.32;
        canvas.drawPath(
          Path()
            ..moveTo(5.8, 10)
            ..cubicTo(5.8, 1.2, 18.2, 1.2, 18.2, 10)
            ..quadraticBezierTo(18.2, 14.7, 20.5, 16.9)
            ..quadraticBezierTo(22, 18.6, 19.6, 18.6)
            ..lineTo(4.4, 18.6)
            ..quadraticBezierTo(2, 18.6, 3.5, 16.9)
            ..quadraticBezierTo(5.8, 14.7, 5.8, 10)
            ..close()
            ..moveTo(9.5, 18.9)
            ..cubicTo(9.5, 23.6, 14.5, 23.6, 14.5, 18.9)
            ..moveTo(12, 3.2)
            ..lineTo(12, 1.8),
          line,
        );
      case Mark.reply:
        canvas.drawPath(
          Path()
            ..moveTo(4.3, 17)
            ..cubicTo(-1.8, 10.6, 4, 3, 12, 3)
            ..cubicTo(26, 3, 26, 20, 12, 20)
            ..lineTo(9.5, 19.8)
            ..lineTo(3, 22)
            ..close(),
          line,
        );
      case Mark.heart:
        canvas.drawPath(
          Path()
            ..moveTo(12, 21)
            ..cubicTo(6, 16.2, 1.5, 13, 1.5, 8.6)
            ..cubicTo(1.5, 2.3, 8.4, .8, 12, 6.2)
            ..cubicTo(15.6, .8, 22.5, 2.3, 22.5, 8.6)
            ..cubicTo(22.5, 13, 18, 16.2, 12, 21)
            ..close(),
          pen,
        );
    }
  }
}
