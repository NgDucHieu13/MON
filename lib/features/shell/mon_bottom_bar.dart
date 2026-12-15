import 'package:material_ui/material_ui.dart';

import '../../app/mon_routes.dart';
import '../../core/design/mon_tokens.dart';
import '../../core/l10n/mon_strings.dart';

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
    final scheme = Theme.of(context).colorScheme;

    Widget tab(MonTab value, Copy label, IconData icon) {
      final active = selected == value;
      return Expanded(
        child: _NavItem(
          key: ValueKey('tab-${value.name}'),
          label: context.t(label),
          icon: icon,
          active: active,
          onTap: () => onSelect(value),
        ),
      );
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(top: BorderSide(color: scheme.outline)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 8, 4, 4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              tab(MonTab.home, Copy.home, Icons.home_outlined),
              tab(MonTab.circles, Copy.circles, Icons.group_outlined),
              Expanded(
                child: _NavItem(
                  key: const ValueKey('tab-camera'),
                  label: context.t(Copy.camera),
                  icon: Icons.photo_camera_outlined,
                  active: false,
                  camera: true,
                  onTap: onCamera,
                ),
              ),
              tab(MonTab.memories, Copy.memories, Icons.photo_library_outlined),
              tab(MonTab.profile, Copy.profile, Icons.person_outline_rounded),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    super.key,
    required this.label,
    required this.icon,
    required this.active,
    required this.onTap,
    this.camera = false,
  });

  final String label;
  final IconData icon;
  final bool active;
  final VoidCallback onTap;
  final bool camera;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: camera ? null : active,
      label: label,
      onTap: onTap,
      child: ExcludeSemantics(
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(MonRadius.md),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: MonSize.minTap),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 2,
                  vertical: MonSpace.xs,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: camera ? MonSize.cameraButton : 44,
                      height: camera ? MonSize.cameraButton : 36,
                      decoration: BoxDecoration(
                        color: camera
                            ? scheme.primary
                            : active
                            ? scheme.primaryContainer
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(
                          camera ? MonRadius.pill : MonRadius.sm,
                        ),
                      ),
                      child: Icon(
                        icon,
                        size: camera ? 27 : 24,
                        color: camera
                            ? scheme.onPrimary
                            : active
                            ? scheme.onPrimaryContainer
                            : scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: MonSpace.xs),
                    Text(
                      label,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: active || camera
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: active
                            ? scheme.onSurface
                            : scheme.onSurfaceVariant,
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
  }
}
