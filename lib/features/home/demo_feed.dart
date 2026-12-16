import 'package:material_ui/material_ui.dart';

import '../../core/widgets/moment_photo.dart';
import '../../core/widgets/mon_icon.dart';
import '../../core/widgets/v2.dart';

class DemoFeed extends StatefulWidget {
  const DemoFeed({super.key});
  @override
  State<DemoFeed> createState() => _DemoFeedState();
}

class _DemoFeedState extends State<DemoFeed> {
  static const photos = [Shot.sea, Shot.beach, Shot.boat];
  static const authors = ['Nam', 'Linh', 'Minh Anh'];
  static const avatars = [Shot.friends, Shot.linh, Shot.minh];
  final controller = PageController(initialPage: 1);
  final likes = <int>{};
  final comments = List.generate(photos.length, (_) => <String>[]);
  int page = 1;
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void _toggle(int i) => setState(() {
    if (!likes.add(i)) likes.remove(i);
  });
  Future<void> _reply() async {
    final list = comments[page];
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (ctx) => _Comments(list),
    );
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final liked = likes.contains(page);
    final times = [
      context.tr('12 phút trước', '12 min ago'),
      context.tr('5 phút trước', '5 min ago'),
      context.tr('Hôm qua', 'Yesterday'),
    ];
    final captions = [
      context.tr('Cà phê bên biển ☕', 'Coffee by the sea ☕'),
      context.tr('Trốn ra biển một hôm 🌊', 'A day by the sea 🌊'),
      context.tr('Nắng cuối ngày', 'The last light of day'),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AspectRatio(
          aspectRatio: 816 / 1038,
          child: PageView.builder(
            key: const ValueKey('feed-pages'),
            controller: controller,
            itemCount: photos.length,
            onPageChanged: (i) => setState(() => page = i),
            itemBuilder: (_, i) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 1),
              child: Semantics(
                button: true,
                label: captions[i],
                child: GestureDetector(
                  onTap: () => showPhotos(context, photos, i),
                  onDoubleTap: () => _toggle(i),
                  child: MomentPhoto(photos[i], radius: 28),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.only(left: 10),
          child: Row(
            children: [
              SizedBox.square(
                dimension: 35,
                child: MomentPhoto(avatars[page], radius: 30),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: authors[page],
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      TextSpan(
                        text: '  ·  ${times[page]}',
                        style: TextStyle(
                          color: colors.onSurfaceVariant,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              IconButton(
                key: const ValueKey('reply'),
                onPressed: _reply,
                tooltip: context.tr('Bình luận', 'Comments'),
                icon: Badge.count(
                  count: comments[page].length,
                  isLabelVisible: comments[page].isNotEmpty,
                  child: MonIcon(
                    Mark.reply,
                    color: colors.onSurfaceVariant,
                    size: 24,
                  ),
                ),
              ),
              IconButton(
                key: const ValueKey('heart'),
                onPressed: () => _toggle(page),
                isSelected: liked,
                tooltip: liked
                    ? context.tr('Bỏ thích', 'Unlike')
                    : context.tr('Thích', 'Like'),
                icon: MonIcon(
                  Mark.heart,
                  active: liked,
                  color: liked
                      ? const Color(0xffef4256)
                      : colors.onSurfaceVariant,
                  size: 26,
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(10, 5, 10, 0),
          child: Text(
            captions[page],
            style: theme.textTheme.bodyLarge?.copyWith(
              fontFamilyFallback: const [
                'Apple Color Emoji',
                'Noto Color Emoji',
                'Segoe UI Emoji',
              ],
            ),
          ),
        ),
        const SizedBox(height: 31),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (int i = 0; i < photos.length; i++)
              Container(
                width: 6,
                height: 6,
                margin: const EdgeInsets.symmetric(horizontal: 4.5),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: i == page ? colors.primary : colors.outline,
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _Comments extends StatefulWidget {
  const _Comments(this.items);
  final List<String> items;
  @override
  State<_Comments> createState() => _CommentsState();
}

class _CommentsState extends State<_Comments> {
  final text = TextEditingController();
  @override
  void dispose() {
    text.dispose();
    super.dispose();
  }

  void _post() {
    if (text.text.trim().isEmpty) return;
    setState(() => widget.items.add(text.text.trim()));
    text.clear();
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
    child: SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            context.tr('Bình luận', 'Comments'),
            style: Theme.of(context).textTheme.titleMedium,
          ),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.all(18),
              children: [
                if (widget.items.isEmpty)
                  Text(
                    context.tr(
                      'Hãy để lại bình luận đầu tiên.',
                      'Leave the first comment.',
                    ),
                    textAlign: TextAlign.center,
                  ),
                for (final item in widget.items)
                  ListTile(
                    title: Text(context.tr('Bạn', 'You')),
                    subtitle: Text(item),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: TextField(
              key: const ValueKey('reply-text'),
              controller: text,
              maxLength: 400,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => _post,
              decoration: InputDecoration(
                labelText: context.tr('Viết bình luận', 'Write a comment'),
                counterText: '',
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  key: const ValueKey('reply-send'),
                  onPressed: _post,
                  tooltip: context.tr('Gửi', 'Send'),
                  icon: const Icon(Icons.send_rounded),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
