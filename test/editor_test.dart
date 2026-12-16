import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mon/core/l10n/editor_copy.dart';
import 'package:mon/features/camera/draft_image.dart';
import 'package:mon/features/editor/editor_model.dart';

import 'auth_test.dart' show keyed, tap;
import 'camera_test.dart' show TestDevice, launchCamera;

void main() {
  test('all tools have translations', () {
    for (final copy in EditorCopy.values) {
      expect(copy.vi.trim(), isNotEmpty);
      expect(copy.en.trim(), isNotEmpty);
    }
  });

  test('rotation maps crop and points to the original image', () {
    const src = Scene(Rect.fromLTWH(0, 0, 80, 50));
    final turned = src.rotate();
    expect(turned.size, const Size(50, 80));
    expect(turned.source(const Offset(10, 25)), const Offset(25, 40));
    final cropped = turned.crop(const Rect.fromLTWH(5, 10, 30, 50));
    expect(cropped.bounds, const Rect.fromLTWH(10, 15, 50, 30));
    expect(cropped.size, const Size(30, 50));
    expect(
      turned.rotate().rotate().rotate().source(const Offset(10, 25)),
      const Offset(10, 25),
    );
  });

  test('undo and redo preserve layers and a new edit discards redo', () {
    final history = EditHistory(const Size(300, 400));
    history.commit(
      history.current.add(InkMark([const Offset(14, 28)], 5, Colors.white)),
    );
    history.commit(history.current.rotate());
    history.undo();
    expect(history.current.layers.length, 1);
    history.redo();
    expect(history.current.turns, 1);
    history.undo();
    history.commit(history.current.crop(const Rect.fromLTWH(0, 0, 50, 60)));
    expect(history.canRedo, isFalse);
    history.undo();
    history.undo();
    expect(history.current.layers, isEmpty);
  });

  testWidgets('text and sticker can be moved independently', (tester) async {
    final scene = const Scene(Rect.fromLTWH(0, 0, 250, 250))
        .add(const LabelMark('MON', Offset(60, 60), 20, Colors.red, 0, 200))
        .add(
          const LabelMark(
            '',
            Offset(150, 150),
            20,
            Colors.red,
            0,
            200,
            icon: Icons.star,
          ),
        );
    expect(scene.labelAt(const Offset(60, 60)), 0);
    final moved = scene.move(1, const Offset(180, 180));
    expect(moved.labelAt(const Offset(180, 180)), 1);
    expect(scene.labelAt(const Offset(150, 150)), 1);
  });

  testWidgets(
    'export rotates pixels, crops to output dimensions and preserves ink',
    (tester) async {
      await tester.runAsync(() async {
        final recorder = ui.PictureRecorder();
        final canvas = Canvas(recorder);
        canvas.drawColor(Colors.black, BlendMode.src);
        canvas.drawRect(
          const Rect.fromLTWH(0, 0, 20, 40),
          Paint()..color = Colors.white,
        );
        final picture = recorder.endRecording();
        final original = await picture.toImage(80, 40);
        final scene = const Scene(Rect.fromLTWH(0, 0, 80, 40))
            .add(InkMark([const Offset(40, 20)], 10, const Color(0xffff0000)))
            .rotate()
            .crop(const Rect.fromLTWH(5, 5, 30, 60));
        final out = await scene.export(original, fromGallery: true);
        expect(out.fromGallery, isTrue);
        final decoder = await ui.instantiateImageCodec(out.bytes);
        final result = (await decoder.getNextFrame()).image;
        final pixels = await result.toByteData();
        expect((result.width, result.height), (30, 60));
        int rgba(int x, int y) => pixels!.getUint32((y * 30 + x) * 4);
        expect(rgba(15, 5), 0xffffffff);
        expect(rgba(15, 35), 0xff0000ff);
        expect(rgba(15, 52), 0x000000ff);
        result.dispose();
        decoder.dispose();
        original.dispose();
        picture.dispose();
      });
    },
  );

  testWidgets(
    'camera preview opens editor and cancellation preserves the draft',
    (tester) async {
      await launchCamera(tester, TestDevice());
      await tap(tester, 'camera-shutter');
      final previous = tester.widget<DraftImage>(find.byType(DraftImage)).draft;
      await tester.tap(keyed('camera-edit'));
      await tester.pump();
      for (var i = 0; i < 30 && keyed('edit-canvas').evaluate().isEmpty; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 15)),
        );
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(keyed('edit-canvas'), findsOneWidget);
      await tester.pumpAndSettle();
      await tap(tester, 'tool-rotate');
      await tap(tester, 'edit-undo');
      await tap(tester, 'edit-redo');
      await tap(tester, 'tool-text');
      await tester.enterText(keyed('editor-text'), 'Chào MON');
      await tap(tester, 'add-label');
      await tap(tester, 'tool-stickers');
      await tap(tester, 'sticker-star');
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await tap(tester, 'edit-discard');
      expect(
        tester.widget<DraftImage>(find.byType(DraftImage)).draft,
        same(previous),
      );
    },
  );
}
