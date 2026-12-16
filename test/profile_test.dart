import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mon/app/mon_app.dart';
import 'package:mon/core/l10n/auth_copy.dart';
import 'package:mon/core/l10n/profile_copy.dart';
import 'package:mon/features/auth/account.dart';
import 'package:mon/features/profile/avatar.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'auth_test.dart' show tap, enter, keyed;
import 'fake_accounts.dart';

Future<FakeAccounts> openProfile(WidgetTester tester) async {
  final api = FakeAccounts(
    uid: 'one',
    verified: true,
    saved: const Profile('An', 'an_mon'),
  );
  await launch(tester, api);
  await tap(tester, 'tab-profile');
  return api;
}

Future<void> back(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('failed status read must be retried before sending a request', (
    tester,
  ) async {
    final api = await openProfile(tester);
    api.pending = true;
    api.offline = true;
    await tap(tester, 'open-account');
    await tap(tester, 'open-deletion');
    expect(find.text(AuthCopy.offline.vi), findsOneWidget);
    expect(keyed('submit-account'), findsNothing);
    api.offline = false;
    await tester.tap(find.text(AuthCopy.retry.vi));
    await tester.pumpAndSettle();
    expect(find.text(ProfileCopy.pending.vi), findsOneWidget);
    expect(keyed('current'), findsNothing);
  });

  testWidgets('edit and account screens support large text on narrow phones', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 620);
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
      tester.platformDispatcher.clearTextScaleFactorTestValue();
    });
    await openProfile(tester);
    await tap(tester, 'edit-profile');
    await enter(tester, 'edit-name', 'Hà');
    await tap(tester, 'save-profile');
    await tap(tester, 'open-account');
    await tap(tester, 'open-deletion');
    await tap(tester, 'confirm-delete');
    expect(tester.takeException(), isNull);
  });

  test('profile supports previous data and round trip with photo', () {
    const original = Profile('An', 'an_mon');
    expect(original.toMap().containsKey('photo'), isFalse);
    expect(Profile.fromMap(original.toMap()).matches(original), isTrue);
    const profile = Profile('Hà', 'ha_mon', 3, 'abc');
    expect(Profile.fromMap(profile.toMap()).matches(profile), isTrue);
    expect(original.matches(profile), isFalse);
  });

  test('profile translations are complete', () {
    for (final copy in ProfileCopy.values) {
      expect(copy.vi.trim(), isNotEmpty);
      expect(copy.en.trim(), isNotEmpty);
    }
  });

  testWidgets('avatar crop and encoding produce a 160px square PNG', (
    tester,
  ) async {
    await tester.runAsync(() async {
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      canvas.drawColor(Colors.orange, BlendMode.src);
      canvas.drawRect(
        const Rect.fromLTWH(40, 0, 80, 80),
        Paint()..color = Colors.green,
      );
      final picture = recorder.endRecording();
      final image = await picture.toImage(160, 80);
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      final result = await encodeAvatar(png!.buffer.asUint8List());
      expect(result, startsWith('iVBORw0KGgo'));
      expect(result.length, lessThanOrEqualTo(150000));
      final codec = await ui.instantiateImageCodec(base64Decode(result));
      final thumb = (await codec.getNextFrame()).image;
      expect(thumb.width, 160);
      expect(thumb.height, 160);
      final pixels = await thumb.toByteData();
      expect(
        pixels!.getUint8(4 * 20 + 1),
        greaterThan(pixels.getUint8(4 * 20)),
      );
      thumb.dispose();
      codec.dispose();
      image.dispose();
      picture.dispose();
    });
  });

  testWidgets('edit name, handle and avatar without losing selected tab', (
    tester,
  ) async {
    final api = await openProfile(tester);
    await tap(tester, 'edit-profile');
    expect(
      tester.widget<FilledButton>(keyed('save-profile')).onPressed,
      isNull,
    );
    await enter(tester, 'edit-name', '  Bảo  ');
    await enter(tester, 'edit-username', 'BAO_123');
    await tap(tester, 'avatar-3');
    await tap(tester, 'save-profile');
    expect(api.saved!.matches(const Profile('Bảo', 'bao_123', 3)), isTrue);
    expect(find.text('@bao_123'), findsOneWidget);
    expect(find.text('Bảo'), findsOneWidget);
    expect(keyed('tab-profile'), findsOneWidget);
  });

  testWidgets('invalid input and unavailable handle leave original intact', (
    tester,
  ) async {
    final api = await openProfile(tester);
    await tap(tester, 'edit-profile');
    await enter(tester, 'edit-name', ' ');
    await enter(tester, 'edit-username', '!');
    await tap(tester, 'save-profile');
    expect(find.text(AuthCopy.nameError.vi), findsOneWidget);
    expect(find.text(AuthCopy.usernameError.vi), findsOneWidget);
    await enter(tester, 'edit-name', 'An');
    await enter(tester, 'edit-username', 'TAKEN');
    await tap(tester, 'save-profile');
    expect(find.text(AuthCopy.taken.vi), findsOneWidget);
    expect(api.saved!.username, 'an_mon');
    await back(tester);
    expect(find.text(ProfileCopy.discard.vi), findsOneWidget);
    await tap(tester, 'discard');
    expect(find.text('@an_mon'), findsOneWidget);
  });

  testWidgets('connection failure keeps the form and allows retry', (
    tester,
  ) async {
    final api = await openProfile(tester);
    await tap(tester, 'edit-profile');
    await enter(tester, 'edit-name', 'Vy');
    api.offline = true;
    await tap(tester, 'save-profile');
    expect(find.text(AuthCopy.offline.vi), findsOneWidget);
    expect(api.saved!.name, 'An');
    api.offline = false;
    await tap(tester, 'save-profile');
    expect(find.text('Vy'), findsOneWidget);
  });

  testWidgets('stale editor cannot overwrite another device', (tester) async {
    final api = await openProfile(tester);
    await tap(tester, 'edit-profile');
    await enter(tester, 'edit-name', 'Vy');
    api.saved = const Profile('Mai', 'mai_mon');
    await tap(tester, 'save-profile');
    expect(find.text(AuthCopy.changed.vi), findsOneWidget);
    await back(tester);
    await tap(tester, 'discard');
    expect(find.text('@mai_mon'), findsOneWidget);
  });

  testWidgets('password change requires matching values and current password', (
    tester,
  ) async {
    final api = await openProfile(tester);
    await tap(tester, 'open-account');
    await tap(tester, 'open-password');
    await enter(tester, 'current', 'incorrect');
    await enter(tester, 'replacement', 'new_pass');
    await enter(tester, 'repeat', 'mismatch');
    await tap(tester, 'submit-account');
    expect(find.text(ProfileCopy.mismatch.vi), findsOneWidget);
    await enter(tester, 'repeat', 'new_pass');
    await tap(tester, 'submit-account');
    expect(find.text(AuthCopy.credentials.vi), findsOneWidget);
    await enter(tester, 'current', 'password');
    await tap(tester, 'submit-account');
    expect(api.password, 'new_pass');
    expect(keyed('open-password'), findsOneWidget);
  });

  testWidgets(
    'account deletion needs consent, can be revoked and never deletes directly',
    (tester) async {
      final api = await openProfile(tester);
      await tap(tester, 'open-account');
      await tap(tester, 'open-deletion');
      expect(
        tester.widget<FilledButton>(keyed('submit-account')).onPressed,
        isNull,
      );
      await tap(tester, 'confirm-delete');
      await enter(tester, 'current', 'wrong');
      await tap(tester, 'submit-account');
      expect(api.pending, isFalse);
      await enter(tester, 'current', 'password');
      await tap(tester, 'submit-account');
      expect(api.pending, isTrue);
      expect(api.uid, 'one');
      await back(tester);
      await tap(tester, 'open-deletion');
      expect(find.text(ProfileCopy.pending.vi), findsOneWidget);
      await tap(tester, 'submit-account');
      expect(api.pending, isFalse);
      expect(api.saved!.name, 'An');
    },
  );

  testWidgets('app restart restores appearance and language', (tester) async {
    final api = await openProfile(tester);
    await tap(tester, 'open-settings');
    await tap(tester, 'locale-en');
    await tap(tester, 'theme-dark');
    final store = await SharedPreferences.getInstance();
    expect(store.getString('language'), 'en');
    expect(store.getString('appearance'), 'dark');
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await tester.pumpWidget(MonApp(accounts: api));
    await tester.pumpAndSettle();
    await tap(tester, 'tab-profile');
    expect(find.text(ProfileCopy.edit.en), findsOneWidget);
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.dark,
    );
  });

  testWidgets('external logout removes the account form and private content', (
    tester,
  ) async {
    final api = await openProfile(tester);
    await tap(tester, 'open-account');
    await tap(tester, 'open-password');
    await enter(tester, 'current', 'password');
    await api.logout();
    await tester.pumpAndSettle();
    expect(keyed('current'), findsNothing);
    expect(find.text(api.email), findsNothing);
    expect(keyed('register'), findsOneWidget);
  });
}
