import 'package:material_ui/material_ui.dart';

import '../../app/mon_routes.dart';
import '../../core/design/mon_tokens.dart';
import '../../core/l10n/mon_strings.dart';
import '../../core/widgets/mon_icon.dart';

class MonBottomBar extends StatelessWidget {
  const MonBottomBar({
    super.key,
    required this.selected,
    required this.onSelect,
    required this.onCamera,
  });
  final MonTab selected;
  final ValueChanged<MonTab> onSelect;
  final VoidCallback onCamera;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    Widget item(MonTab? tab, Copy copy, Mark mark) {
      final active = selected == tab;
      final camera = tab == null;
      final label = context.t(copy);
      return Expanded(
        child: Semantics(
          selected: camera ? null : active,
          button: true,
          label: label,
          child: Tooltip(
            message: label,
            excludeFromSemantics: true,
            child: InkResponse(
              key: ValueKey('tab-${tab?.name ?? "camera"}'),
              onTap: camera ? onCamera : () => onSelect(tab),
              radius: 26,
              child: SizedBox(
                height: 62,
                child: Center(
                  child: camera
                      ? const DecoratedBox(
                          decoration: BoxDecoration(
                            color: MonColors.primary,
                            shape: BoxShape.circle,
                          ),
                          child: SizedBox.square(
                            dimension: 48,
                            child: Center(
                              child: MonIcon(
                                Mark.camera,
                                color: Colors.white,
                                size: 27,
                              ),
                            ),
                          ),
                        )
                      : MonIcon(
                          mark,
                          active: active,
                          color: active
                              ? colors.primary
                              : colors.onSurfaceVariant,
                          size: tab == MonTab.circles ? 30 : 27,
                        ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return SafeArea(
      top: false,
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Row(
            children: [
              item(MonTab.home, Copy.home, Mark.home),
              item(MonTab.circles, Copy.circles, Mark.people),
              item(null, Copy.camera, Mark.camera),
              item(MonTab.memories, Copy.memories, Mark.photos),
              item(MonTab.profile, Copy.profile, Mark.person),
            ],
          ),
        ),
      ),
    );
  }
}
