import 'package:material_ui/material_ui.dart';

import '../../core/l10n/mon_strings.dart';
import '../../core/widgets/moment_photo.dart';
import '../../core/widgets/mon_card.dart';
import '../../core/widgets/v2.dart';

class MemoriesScreen extends StatefulWidget {
  const MemoriesScreen({super.key, required this.demo});
  final bool demo;
  @override
  State<MemoriesScreen> createState() => _MemoriesScreenState();
}

class _MemoriesScreenState extends State<MemoriesScreen> {
  static const photos = {
    12: [
      Shot.smile,
      Shot.cat,
      Shot.drinks,
      Shot.boat,
      Shot.friends,
      Shot.flowers,
    ],
    11: [Shot.rice, Shot.pho, Shot.bike],
  };
  int? filter;
  String month(int n) =>
      context.tr('Tháng $n, 2026', n == 12 ? 'December 2026' : 'November 2026');
  Future<void> _pick() async {
    final value = await showModalBottomSheet<int>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final m in [0, ...photos.keys])
              ListTile(
                key: ValueKey('month-$m'),
                title: Text(
                  m == 0 ? ctx.tr('Tất cả các tháng', 'All months') : month(m),
                ),
                trailing: (filter ?? 0) == m ? const Icon(Icons.check) : null,
                onTap: () => Navigator.of(ctx).pop(m),
              ),
          ],
        ),
      ),
    );
    if (mounted && value != null)
      setState(() => filter = value == 0 ? null : value);
  }

  @override
  Widget build(BuildContext context) => V2Page(
    padding: 12,
    children: [
      Padding(
        padding: const EdgeInsets.only(left: 5),
        child: V2Title(
          context.t(Copy.memoriesTitle),
          widget.demo
              ? IconButton(
                  key: const ValueKey('calendar'),
                  onPressed: _pick,
                  tooltip: context.tr('Chọn tháng', 'Choose month'),
                  icon: Icon(
                    Icons.calendar_month_outlined,
                    color: Theme.of(context).colorScheme.primary,
                    size: 26,
                  ),
                )
              : const SizedBox(),
        ),
      ),
      if (!widget.demo) ...[
        const SizedBox(height: 22),
        MonEmptyCard(
          icon: Icons.photo_library_outlined,
          title: context.t(Copy.emptyMemories),
          description: context.t(Copy.emptyMemoriesBody),
        ),
      ] else
        for (final m in photos.keys)
          if (filter == null || filter == m) ...[
            Padding(
              padding: EdgeInsets.fromLTRB(
                4,
                m == 11 && filter == null ? 48 : 28,
                0,
                14,
              ),
              child: Text(
                month(m),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -.35,
                ),
              ),
            ),
            GridView.count(
              primary: false,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              crossAxisCount: 3,
              mainAxisSpacing: 4,
              crossAxisSpacing: 4,
              children: [
                for (final (i, shot) in photos[m]!.indexed)
                  Semantics(
                    button: true,
                    label: context.tr(
                      'Ảnh ${i + 1}, ${month(m)}',
                      'Photo ${i + 1}, ${month(m)}',
                    ),
                    child: GestureDetector(
                      key: ValueKey('memory-$m-$i'),
                      onTap: () => showPhotos(context, photos[m]!, i),
                      child: MomentPhoto(shot, radius: 9),
                    ),
                  ),
              ],
            ),
          ],
    ],
  );
}
