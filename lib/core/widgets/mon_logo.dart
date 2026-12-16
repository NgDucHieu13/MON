import 'package:material_ui/material_ui.dart';

class MonLogo extends StatelessWidget {
  const MonLogo({super.key, required this.size, this.showName = true});

  final double size;
  final bool showName;

  @override
  Widget build(BuildContext context) {
    final mark = Image.asset(
      'assets/mon_logo.png',
      width: size,
      height: size,
      filterQuality: FilterQuality.medium,
      excludeFromSemantics: showName,
      semanticLabel: showName ? null : 'MON',
    );
    if (!showName) return mark;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        mark,
        SizedBox(width: size * 0.2),
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              'MON.',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurface,
                fontWeight: FontWeight.w900,
                fontSize: size * 0.6,
                letterSpacing: -size * 0.025,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
