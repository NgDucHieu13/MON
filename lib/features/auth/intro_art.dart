import 'package:material_ui/material_ui.dart';

import '../../core/design/mon_tokens.dart';

/// Small vector postcards that scale with the onboarding column.
class IntroArt extends StatelessWidget {
  const IntroArt(this.index, {super.key});
  final int index;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: SizedBox(
        height: 204,
        child: FittedBox(
          fit: BoxFit.contain,
          child: SizedBox(
            width: 308,
            height: 204,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 192,
                  height: 192,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: scheme.primaryContainer,
                  ),
                ),
                for (int i = 0; i <= index; i++)
                  Transform.translate(
                    offset: Offset((i - index / 2) * 72, i == 1 ? -7 : 4),
                    child: Transform.rotate(
                      angle: index == 0 ? -0.09 : (i - index / 2) * 0.25,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: MonColors.white,
                          borderRadius: BorderRadius.circular(22),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x260E0826),
                              blurRadius: 16,
                              offset: Offset(0, 7),
                            ),
                          ],
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(7),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: CustomPaint(
                              size: const Size.square(120),
                              painter: _Landscape(i),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                Positioned(
                  right: 32,
                  top: 8,
                  child: Icon(
                    Icons.auto_awesome,
                    size: 32,
                    color: scheme.onPrimaryContainer,
                  ),
                ),
                Positioned(
                  bottom: 12,
                  left: 46,
                  child: CircleAvatar(
                    backgroundColor: MonColors.mint,
                    child: Icon(
                      const [
                        Icons.widgets_outlined,
                        Icons.favorite_outline,
                        Icons.people_outline,
                      ][index],
                      color: MonColors.ink,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Landscape extends CustomPainter {
  const _Landscape(this.index);
  final int index;
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    canvas.drawColor(
      const [Color(0xFFFFE5CB), MonColors.primary, Color(0xFFD7EEF3)][index],
      BlendMode.srcOver,
    );
    canvas.drawCircle(
      Offset(82 - index * 22.0, 34),
      16,
      paint..color = index == 1 ? MonColors.cream : const Color(0xFFF8956B),
    );
    canvas.drawOval(
      Rect.fromLTWH(-55 + index * 46, 58, 180, 160),
      paint..color = index == 1 ? MonColors.accent : const Color(0xFF77AC9B),
    );
    canvas.drawOval(
      Rect.fromLTWH(12 - index * 38, 77, 180, 100),
      paint
        ..color = index == 1
            ? const Color(0xFF463769)
            : const Color(0xFF36665F),
    );
  }

  @override
  bool shouldRepaint(_Landscape oldDelegate) => index != oldDelegate.index;
}
