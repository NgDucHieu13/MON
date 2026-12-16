import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Only the photographic regions are drawn. All controls and labels are native widgets.
enum Shot {
  beach('feed', 23, 263, 806, 1028),
  linh('feed', 221, 404, 477, 477),
  sea('cafe', 23, 204, 888, 1166),
  minh('avatar', 316, 282, 302, 302),
  best('groups', 46, 410, 204, 201),
  family('groups', 46, 646, 204, 201),
  trip('groups', 46, 884, 204, 201),
  coffee('groups', 46, 1123, 204, 202),
  smile('months', 33, 471, 278, 278),
  cat('months', 329, 471, 276, 278),
  drinks('months', 623, 471, 278, 278),
  boat('months', 33, 768, 278, 279),
  friends('months', 329, 768, 276, 279),
  flowers('months', 623, 768, 278, 279),
  rice('months', 33, 1193, 278, 275),
  pho('months', 329, 1193, 276, 275),
  bike('months', 623, 1193, 278, 275);

  const Shot(this.sheet, this.x, this.y, this.width, this.height);
  final String sheet;
  final double x, y, width, height;
  String get path => 'assets/v2/$sheet.png';
}

class MomentPhoto extends StatelessWidget {
  const MomentPhoto(this.photo, {super.key, this.radius = 0});
  final Shot photo;
  final double radius;
  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(radius),
    child: LayoutBuilder(
      builder: (context, box) {
        final scale = math.max(
          box.maxWidth / photo.width,
          box.maxHeight / photo.height,
        );
        final feed = photo.sheet == 'feed';
        return Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(color: Theme.of(context).colorScheme.primaryContainer),
            Positioned(
              left: (box.maxWidth - photo.width * scale) / 2 - photo.x * scale,
              top: (box.maxHeight - photo.height * scale) / 2 - photo.y * scale,
              width: (feed ? 852 : 934) * scale,
              height:
                  (feed
                      ? 1846
                      : photo.sheet == 'avatar'
                      ? 1683
                      : 1684) *
                  scale,
              child: Image.asset(
                photo.path,
                fit: BoxFit.fill,
                excludeFromSemantics: true,
                filterQuality: FilterQuality.medium,
              ),
            ),
          ],
        );
      },
    ),
  );
}

Future<void> showPhotos(BuildContext context, List<Shot> photos, int start) {
  return Navigator.of(context).push<void>(
    MaterialPageRoute<void>(
      builder: (_) => _Viewer(photos, start),
      fullscreenDialog: true,
    ),
  );
}

class _Viewer extends StatefulWidget {
  const _Viewer(this.photos, this.start);
  final List<Shot> photos;
  final int start;
  @override
  State<_Viewer> createState() => _ViewerState();
}

class _ViewerState extends State<_Viewer> {
  late int index = widget.start;
  late final pages = PageController(initialPage: index);
  @override
  void dispose() {
    pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.black,
    appBar: AppBar(
      backgroundColor: Colors.black,
      foregroundColor: Colors.white,
      centerTitle: true,
      leading: const CloseButton(),
      title: Text(
        '${index + 1} / ${widget.photos.length}',
        style: const TextStyle(color: Colors.white),
      ),
    ),
    body: SafeArea(
      child: PageView.builder(
        controller: pages,
        itemCount: widget.photos.length,
        onPageChanged: (i) => setState(() => index = i),
        itemBuilder: (_, i) {
          final p = widget.photos[i];
          return InteractiveViewer(
            maxScale: 4,
            child: Center(
              child: AspectRatio(
                aspectRatio: p.width / p.height,
                child: MomentPhoto(p, radius: p.width * .045),
              ),
            ),
          );
        },
      ),
    ),
  );
}
