import 'dart:async';
import 'dart:convert';
import 'dart:ui' as ui;

import 'package:camera/camera.dart' show XFile;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mon/app/mon_app.dart';
import 'package:mon/core/l10n/camera_copy.dart';
import 'package:mon/features/auth/account.dart';
import 'package:mon/features/camera/capture_session.dart';
import 'package:mon/features/camera/draft_image.dart';
import 'package:mon/features/camera/photo_source.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'auth_test.dart' show keyed, tap;
import 'fake_accounts.dart';

PhotoDraft sample({bool gallery = false}) => PhotoDraft(
  base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=',
  ),
  fromGallery: gallery,
);

class TestDevice implements PhotoSource {
  bool running = false;
  bool frontLens = true;
  bool light = false;
  bool flashFails = false;
  int opens = 0;
  int captures = 0;
  int settingsCount = 0;
  PhotoIssue? openError;
  PhotoIssue? pickerError;
  PhotoIssue? shutterError;
  PhotoDraft? selection;
  Completer<PhotoDraft>? delayed;
  Completer<void>? opening;

  @override
  Future<LensInfo> open({required bool front}) async {
    opens++;
    if (openError != null) throw openError!;
    await opening?.future;
    if (running) throw StateError('Concurrent camera handles');
    running = true;
    return LensInfo(front: front, canSwitch: frontLens, canFlash: !front);
  }

  @override
  Widget preview() =>
      const ColoredBox(key: ValueKey('viewfinder'), color: Colors.green);

  @override
  Future<void> flash(bool enabled) async {
    if (flashFails) throw PhotoIssue.flash;
    light = enabled;
  }

  @override
  Future<PhotoDraft> capture() async {
    captures++;
    if (shutterError != null) throw shutterError!;
    return delayed == null ? sample() : await delayed!.future;
  }

  @override
  Future<PhotoDraft?> pick() async {
    if (running)
      throw StateError('Camera must be released before gallery opens');
    if (pickerError != null) throw pickerError!;
    return selection;
  }

  @override
  Future<void> settings() async {
    settingsCount++;
  }

  @override
  Future<void> release() async {
    running = false;
    light = false;
  }
}

Future<FakeAccounts> launchCamera(
  WidgetTester tester,
  TestDevice device, {
  bool home = false,
  bool english = false,
}) async {
  final accounts = FakeAccounts(
    uid: 'one',
    verified: true,
    saved: const Profile('Lan', 'lan_mon'),
  );
  SharedPreferences.setMockInitialValues({
    'introSeen': true,
    'language': english ? 'en' : 'vi',
  });
  addTearDown(accounts.dispose);
  await tester.pumpWidget(
    MonApp(accounts: accounts, photoSource: () => device),
  );
  await tester.pumpAndSettle();
  expect(device.opens, 0);
  await tap(tester, home ? 'home-camera' : 'tab-camera');
  return accounts;
}

void main() {
  testWidgets('returning from settings retries denied access once', (
    tester,
  ) async {
    final device = TestDevice()..openError = PhotoIssue.denied;
    await launchCamera(tester, device);
    await tap(tester, 'camera-settings');
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pumpAndSettle();
    device.openError = null;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(device.opens, 2);
    expect(keyed('viewfinder'), findsOneWidget);
    await tap(tester, 'camera-close');
    expect(device.running, isFalse);
  });

  testWidgets('previous account draft is removed on logout', (tester) async {
    final device = TestDevice();
    final api = await launchCamera(tester, device);
    await tap(tester, 'camera-shutter');
    await tap(tester, 'camera-use');
    expect(keyed('open-draft'), findsOneWidget);
    await api.logout();
    await tester.pumpAndSettle();
    expect(find.byType(DraftImage, skipOffstage: false), findsNothing);
    await api.login('next@example.test', 'password');
    await tester.pumpAndSettle();
    expect(keyed('tab-home'), findsOneWidget);
    expect(keyed('open-draft'), findsNothing);
  });

  test('camera copy covers both languages', () {
    for (final copy in CameraCopy.values) {
      expect(copy.en.trim(), isNotEmpty);
      expect(copy.vi.trim(), isNotEmpty);
    }
  });

  testWidgets('PNG import preserves aspect ratio and caps long edge', (
    tester,
  ) async {
    await tester.runAsync(() async {
      final recorder = ui.PictureRecorder();
      Canvas(recorder).drawColor(Colors.green, BlendMode.src);
      final picture = recorder.endRecording();
      final raw = await picture.toImage(2400, 1200);
      final png = await raw.toByteData(format: ui.ImageByteFormat.png);
      final draft = await preparePhoto(
        XFile.fromData(png!.buffer.asUint8List()),
        fromGallery: true,
      );
      final codec = await ui.instantiateImageCodec(draft.bytes);
      final thumb = (await codec.getNextFrame()).image;
      expect((thumb.width, thumb.height), (1920, 960));
      expect(draft.fromGallery, isTrue);
      thumb.dispose();
      codec.dispose();
      raw.dispose();
      picture.dispose();
    });
  });

  testWidgets('corrupt gallery file is rejected', (tester) async {
    await tester.runAsync(() async {
      await expectLater(
        preparePhoto(XFile.fromData(base64Decode('YWJj')), fromGallery: true),
        throwsA(PhotoIssue.invalid),
      );
    });
  });

  test('single lens device, errors and suspended camera', () async {
    final device = TestDevice()..frontLens = false;
    final camera = CaptureSession(device);
    addTearDown(camera.dispose);
    await camera.start();
    await camera.switchLens();
    expect(device.opens, 1);
    device.flashFails = true;
    await camera.toggleFlash();
    expect(camera.flashOn, isFalse);
    expect(camera.notice, PhotoIssue.flash);
    device.shutterError = PhotoIssue.capture;
    await camera.capture();
    expect(camera.notice, PhotoIssue.capture);
    expect(camera.live, isTrue);
    camera.setActive(false);
    await camera.capture();
    expect(device.captures, 1);
    expect(device.running, isFalse);
  });

  test(
    'only one picture can be taken at a time, disposal drops late output',
    () async {
      final device = TestDevice()..delayed = Completer<PhotoDraft>();
      final camera = CaptureSession(device);
      await camera.start();
      final first = camera.capture();
      await camera.capture();
      await camera.switchLens();
      expect(device.captures, 1);
      expect(device.opens, 1);
      camera.dispose();
      device.delayed!.complete(sample());
      await first;
      expect(camera.review, isNull);
      expect(device.running, isFalse);
    },
  );

  test(
    'late initialization releases the camera after screen closure',
    () async {
      final device = TestDevice()..opening = Completer<void>();
      final camera = CaptureSession(device);
      final started = camera.start();
      await Future<void>.delayed(Duration.zero);
      expect(device.opens, 1);
      camera.dispose();
      device.opening!.complete();
      await started;
      expect(device.running, isFalse);
    },
  );

  testWidgets(
    'switches lenses, changes flash, captures, retakes and reviews a draft',
    (tester) async {
      final device = TestDevice();
      await launchCamera(tester, device, home: true);
      expect(keyed('viewfinder'), findsOneWidget);
      await tap(tester, 'camera-flash');
      expect(device.light, isTrue);
      await tap(tester, 'camera-flip');
      expect(device.light, isFalse);
      expect(keyed('camera-flash'), findsNothing);
      await tap(tester, 'camera-shutter');
      expect(device.running, isFalse);
      expect(keyed('camera-use'), findsOneWidget);
      await tap(tester, 'camera-retake');
      expect(device.running, isTrue);
      await tap(tester, 'camera-shutter');
      await tap(tester, 'camera-use');
      expect(device.captures, 2);
      expect(keyed('open-draft'), findsOneWidget);
      final previousOpens = device.opens;
      await tap(tester, 'open-draft');
      expect(device.opens, previousOpens);
      await tap(tester, 'camera-close');
      await tap(tester, 'remove-draft');
      await tap(tester, 'confirm-remove-draft');
      expect(keyed('open-draft'), findsNothing);
    },
  );

  testWidgets(
    'denial still allows a gallery draft and cancellation preserves it',
    (tester) async {
      final device = TestDevice()
        ..openError = PhotoIssue.denied
        ..selection = sample(gallery: true);
      await launchCamera(tester, device, english: true);
      expect(find.text(CameraCopy.noPermission.en), findsOneWidget);
      await tap(tester, 'camera-settings');
      expect(device.settingsCount, 1);
      await tap(tester, 'camera-gallery');
      expect(find.text(CameraCopy.other.en), findsOneWidget);
      device.selection = null;
      await tap(tester, 'camera-retake');
      expect(keyed('camera-use'), findsOneWidget);
      await tap(tester, 'camera-use');
      expect(
        tester.widget<DraftImage>(find.byType(DraftImage)).draft.fromGallery,
        isTrue,
      );
      expect(device.opens, 1);
    },
  );

  testWidgets('failed access and cancelled gallery return to a usable camera', (
    tester,
  ) async {
    final device = TestDevice()..openError = PhotoIssue.unavailable;
    await launchCamera(tester, device);
    expect(find.text(CameraCopy.noCamera.vi), findsOneWidget);
    device.openError = null;
    await tap(tester, 'camera-retry');
    await tap(tester, 'camera-gallery');
    expect(keyed('viewfinder'), findsOneWidget);
    device.pickerError = PhotoIssue.galleryDenied;
    await tap(tester, 'camera-gallery');
    expect(keyed('gallery-settings'), findsOneWidget);
    expect(device.running, isTrue);
  });

  testWidgets(
    'resume restores the viewfinder but does not reopen it over a photo',
    (tester) async {
      final device = TestDevice();
      final api = await launchCamera(tester, device);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await tester.pumpAndSettle();
      expect(device.running, isFalse);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(device.running, isTrue);
      await tap(tester, 'camera-shutter');
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(device.running, isFalse);
      expect(keyed('camera-use'), findsOneWidget);
      await api.logout();
      await tester.pumpAndSettle();
      expect(find.byType(DraftImage), findsNothing);
      expect(keyed('register'), findsOneWidget);
    },
  );

  testWidgets('new draft cannot silently overwrite the current one', (
    tester,
  ) async {
    final device = TestDevice();
    await launchCamera(tester, device);
    await tap(tester, 'camera-shutter');
    await tap(tester, 'camera-use');
    await tap(tester, 'tab-camera');
    device.selection = sample(gallery: true);
    await tap(tester, 'camera-gallery');
    await tap(tester, 'camera-use');
    await tap(tester, 'keep-old');
    expect(
      tester.widget<DraftImage>(find.byType(DraftImage)).draft.fromGallery,
      isFalse,
    );
    await tap(tester, 'tab-camera');
    await tap(tester, 'camera-gallery');
    await tap(tester, 'camera-use');
    await tap(tester, 'replace-draft');
    expect(
      tester.widget<DraftImage>(find.byType(DraftImage)).draft.fromGallery,
      isTrue,
    );
  });

  testWidgets('compact landscape and enlarged text support gallery fallback', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(580, 320);
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
      tester.platformDispatcher.clearTextScaleFactorTestValue();
    });
    final device = TestDevice()
      ..openError = PhotoIssue.restricted
      ..selection = sample(gallery: true);
    await launchCamera(tester, device);
    await tap(tester, 'camera-gallery');
    await tap(tester, 'camera-use');
    expect(tester.takeException(), isNull);
  });
}
