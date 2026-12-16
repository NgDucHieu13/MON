import 'package:material_ui/material_ui.dart';

import '../../core/l10n/mon_strings.dart';
import '../../core/widgets/moment_photo.dart';
import '../../core/widgets/mon_card.dart';
import '../../core/widgets/v2.dart';

class CirclesScreen extends StatefulWidget {
  const CirclesScreen({super.key, required this.demo});
  final bool demo;
  @override
  State<CirclesScreen> createState() => _CirclesScreenState();
}

class _Group {
  const _Group(this.vi, this.en, this.count, this.photo);
  final String vi, en;
  final int count;
  final Shot? photo;
}

class _CirclesScreenState extends State<CirclesScreen> {
  final groups = <_Group>[
    const _Group('Hội bạn thân', 'Best friends', 5, Shot.best),
    const _Group('Gia đình', 'Family', 6, Shot.family),
    const _Group('Đi đâu đó', 'Road trips', 4, Shot.trip),
    const _Group('Cà phê cuối tuần', 'Weekend coffee', 3, Shot.coffee),
  ];
  Future<void> _add() async {
    String name = '';
    final value = await showDialog<String>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, refresh) => AlertDialog(
          scrollable: true,
          title: Text(ctx.tr('Tạo nhóm', 'New group')),
          content: TextField(
            key: const ValueKey('new-group-name'),
            autofocus: true,
            textCapitalization: TextCapitalization.sentences,
            maxLength: 40,
            decoration: InputDecoration(
              labelText: ctx.tr('Tên nhóm', 'Group name'),
            ),
            onChanged: (s) => refresh(() => name = s.trim()),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(ctx.tr('Hủy', 'Cancel')),
            ),
            FilledButton(
              key: const ValueKey('save-group'),
              onPressed: name.isEmpty ? null : () => Navigator.pop(ctx, name),
              child: Text(ctx.tr('Tạo', 'Create')),
            ),
          ],
        ),
      ),
    );
    if (value != null && mounted)
      setState(() => groups.insert(0, _Group(value, value, 1, null)));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context), c = theme.colorScheme;
    return V2Page(
      padding: 17,
      children: [
        V2Title(
          context.t(Copy.circlesTitle),
          widget.demo
              ? IconButton(
                  key: const ValueKey('add-group'),
                  onPressed: _add,
                  tooltip: context.tr('Thêm nhóm', 'Add group'),
                  icon: CircleAvatar(
                    backgroundColor: c.primaryContainer,
                    foregroundColor: c.primary,
                    radius: 17,
                    child: const Icon(Icons.add_rounded, size: 24),
                  ),
                )
              : const SizedBox(),
        ),
        const SizedBox(height: 18),
        if (!widget.demo)
          MonEmptyCard(
            icon: Icons.group_outlined,
            title: context.t(Copy.emptyCircles),
            description: context.t(Copy.emptyCirclesBody),
          )
        else ...[
          for (final (i, g) in groups.indexed) ...[
            _row(g, context.tr(g.vi, g.en), i),
            if (i < groups.length - 1)
              Divider(height: 1, thickness: .7, indent: 102, color: c.outline),
          ],
          const SizedBox(height: 42),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.lock_outline_rounded,
                size: 17,
                color: c.onSurfaceVariant,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  context.tr(
                    'Chỉ thành viên mới xem được ảnh',
                    'Only members can see photos',
                  ),
                  style: TextStyle(color: c.onSurfaceVariant, fontSize: 13),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _row(_Group group, String title, int i) {
    final c = Theme.of(context).colorScheme;
    final n = group.count;
    final members = context.tr(
      '$n thành viên',
      n == 1 ? '1 member' : '$n members',
    );
    final picture = group.photo;
    return InkWell(
      key: ValueKey('group-$i'),
      borderRadius: BorderRadius.circular(14),
      onTap: () => showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        isScrollControlled: true,
        useSafeArea: true,
        builder: (ctx) => SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: Theme.of(ctx).textTheme.titleLarge,
                  textAlign: TextAlign.center,
                ),
                Text(members),
                const SizedBox(height: 18),
                if (picture != null)
                  SizedBox.square(
                    dimension: 234,
                    child: MomentPhoto(picture, radius: 46),
                  )
                else
                  Text(
                    ctx.tr(
                      'Nhóm mới của bạn chưa có ảnh.',
                      'Your new group has no photos yet.',
                    ),
                  ),
                const SizedBox(height: 18),
                Text(
                  ctx.tr(
                    'Nhóm mẫu chỉ có trong phiên demo này.',
                    'This group only exists in this demo session.',
                  ),
                ),
                if (picture == null)
                  TextButton(
                    onPressed: () {
                      setState(() => groups.remove(group));
                      Navigator.pop(ctx);
                    },
                    child: Text(ctx.tr('Xóa nhóm', 'Delete group')),
                  ),
              ],
            ),
          ),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 11),
        child: Row(
          children: [
            SizedBox.square(
              dimension: MediaQuery.sizeOf(context).width < 360 ? 72 : 88,
              child: picture == null
                  ? DecoratedBox(
                      decoration: BoxDecoration(
                        color: c.primaryContainer,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Icon(
                        Icons.people_outline_rounded,
                        color: c.primary,
                        size: 34,
                      ),
                    )
                  : MomentPhoto(picture, radius: 18),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -.45,
                    ),
                  ),
                  Text(
                    members,
                    style: TextStyle(fontSize: 14, color: c.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: c.onSurfaceVariant.withValues(alpha: .65),
            ),
          ],
        ),
      ),
    );
  }
}
