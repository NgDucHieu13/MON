import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mon/core/l10n/auth_copy.dart';
import 'package:mon/features/auth/account.dart';

import 'fake_accounts.dart';

Finder keyed(String key) => find.byKey(ValueKey(key));

Future<void> tap(WidgetTester tester, String key) async {
  await tester.ensureVisible(keyed(key));
  await tester.pumpAndSettle();
  await tester.tap(keyed(key));
  await tester.pumpAndSettle();
}

Future<void> enter(WidgetTester tester, String key, String value) async {
  await tester.enterText(keyed(key), value);
  await tester.pumpAndSettle();
}

void main() {
  test('normalization and validation', () {
    expect(AccountInput.normalize('  An_19 '), 'an_19');
    for (final bad in ['ab', 'a/b', 'a b', 'ábc', 'a' * 21]) {
      expect(AccountInput.username(bad), isFalse);
    }
    expect(AccountInput.username('AN_19'), isTrue);
    expect(AccountInput.name('  '), isFalse);
    expect(AccountInput.name('Đỗ An'), isTrue);
    expect(AccountInput.name('a' * 41), isFalse);
    expect(AccountInput.email(' a@b.com '), isTrue);
    expect(AccountInput.email('bad@'), isFalse);
  });

  test('all auth copy has two translations', () {
    for (final label in AuthCopy.values) {
      expect(label.vi.trim(), isNotEmpty);
      expect(label.en.trim(), isNotEmpty);
    }
  });

  testWidgets('onboarding, language and password reset', (tester) async {
    final api = FakeAccounts();
    await launch(tester, api, introSeen: false);
    for (final page in [
      AuthCopy.introWidget,
      AuthCopy.introDual,
      AuthCopy.introCircle,
    ]) {
      expect(find.text(page.vi), findsOneWidget);
      await tap(tester, 'primary');
    }
    await tap(tester, 'welcome-en');
    expect(find.text(AuthCopy.tagline.en), findsOneWidget);
    await tap(tester, 'primary');
    await tap(tester, 'forgot');
    await tap(tester, 'primary');
    expect(find.text(AuthCopy.invalidEmail.en), findsOneWidget);
    await enter(tester, 'email', 'me@example.test');
    await tap(tester, 'primary');
    expect(api.resetEmail, 'me@example.test');
    expect(find.text(AuthCopy.sentReset.en), findsOneWidget);
    await tap(tester, 'primary');
    expect(keyed('password'), findsOneWidget);
  });

  testWidgets('signup to logout with verification and duplicate username', (
    tester,
  ) async {
    final api = FakeAccounts();
    await launch(tester, api, introSeen: false);
    await tap(tester, 'skip');
    await tap(tester, 'register');
    expect(tester.widget<FilledButton>(keyed('primary')).onPressed, isNull);
    await tap(tester, 'accept');
    await enter(tester, 'email', 'an@example.test');
    await enter(tester, 'password', 'short');
    await tap(tester, 'primary');
    expect(find.text(AuthCopy.weak.vi), findsOneWidget);
    await enter(tester, 'password', 'password');
    await tap(tester, 'primary');
    expect(api.verificationCount, 1);
    expect(find.text('an@example.test'), findsOneWidget);
    expect(tester.widget<TextButton>(keyed('resend')).onPressed, isNull);
    await tap(tester, 'primary');
    expect(find.text(AuthCopy.unverified.vi), findsOneWidget);
    expect(keyed('tab-home'), findsNothing);
    await tester.pump(const Duration(seconds: 61));
    await tap(tester, 'resend');
    expect(api.verificationCount, 2);
    api.verified = true;
    await tap(tester, 'primary');
    await enter(tester, 'name', 'An');
    await enter(tester, 'username', 'TAKEN');
    await tap(tester, 'primary');
    expect(find.text(AuthCopy.taken.vi), findsOneWidget);
    await enter(tester, 'username', 'An_Mon');
    await tap(tester, 'primary');
    expect(api.saved?.username, 'an_mon');
    await enter(tester, 'username', 'taken');
    await tap(tester, 'primary');
    expect(find.text('Đã tìm thấy @taken'), findsOneWidget);
    await tap(tester, 'skip');
    await tap(tester, 'skip');
    await tap(tester, 'tab-profile');
    expect(find.text('@an_mon'), findsOneWidget);
    await tap(tester, 'logout');
    expect(api.uid, isNull);
    expect(keyed('register'), findsOneWidget);
    expect(keyed('tab-home'), findsNothing);
    expect(find.text('@an_mon'), findsNothing);
  });

  testWidgets('bad password and returning user login', (tester) async {
    final api = FakeAccounts(
      verified: true,
      saved: const Profile('An', 'an_mon'),
    );
    await launch(tester, api);
    await tap(tester, 'primary');
    await enter(tester, 'email', 'an@example.test');
    await enter(tester, 'password', 'wrong');
    await tap(tester, 'primary');
    expect(find.text(AuthCopy.credentials.vi), findsOneWidget);
    await enter(tester, 'password', 'password');
    await tap(tester, 'primary');
    expect(keyed('tab-home'), findsOneWidget);
  });

  testWidgets(
    'unverified session blocks camera and logout removes verification',
    (tester) async {
      final api = FakeAccounts(uid: 'one');
      await launch(tester, api);
      expect(keyed('resend'), findsOneWidget);
      Navigator.of(tester.element(keyed('resend'))).pushNamed<void>('/camera');
      await tester.pumpAndSettle();
      expect(keyed('camera-close'), findsNothing);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await tap(tester, 'logout');
      expect(keyed('register'), findsOneWidget);
    },
  );

  testWidgets('external logout discards settings route', (tester) async {
    final api = FakeAccounts(
      uid: 'one',
      verified: true,
      saved: const Profile('An', 'an_mon'),
    );
    await launch(tester, api);
    await tap(tester, 'tab-profile');
    await tap(tester, 'open-settings');
    await api.logout();
    await tester.pumpAndSettle();
    expect(keyed('locale-en'), findsNothing);
    expect(keyed('tab-profile'), findsNothing);
    expect(keyed('register'), findsOneWidget);
  });

  testWidgets(
    'failed restore stays locked until retry and profile completion',
    (tester) async {
      final api = FakeAccounts(uid: 'one', verified: true)..offline = true;
      await launch(tester, api);
      expect(find.text(AuthCopy.offline.vi), findsOneWidget);
      expect(keyed('tab-home'), findsNothing);
      api.offline = false;
      await tap(tester, 'primary');
      expect(keyed('name'), findsOneWidget);
      expect(keyed('tab-home'), findsNothing);
    },
  );

  testWidgets('configuration error can be retried', (tester) async {
    final api = FakeAccounts()..broken = true;
    await launch(tester, api);
    expect(find.text(AuthCopy.setup.vi), findsOneWidget);
    api.broken = false;
    await tap(tester, 'primary');
    expect(keyed('register'), findsOneWidget);
  });

  testWidgets('small screen with large text supports signup', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 580);
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
      tester.platformDispatcher.clearTextScaleFactorTestValue();
    });
    await launch(tester, FakeAccounts(), introSeen: false);
    await tap(tester, 'skip');
    await tap(tester, 'register');
    await tap(tester, 'accept');
    await tap(tester, 'primary');
    expect(tester.takeException(), isNull);
  });
  testWidgets('return from email verification refreshes the session', (
    tester,
  ) async {
    final api = FakeAccounts(uid: 'one');
    await launch(tester, api);
    expect(keyed('resend'), findsOneWidget);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    api.verified = true;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(keyed('username'), findsOneWidget);
    expect(keyed('tab-home'), findsNothing);
  });

  testWidgets('failed resume closes the private camera route', (tester) async {
    final api = FakeAccounts(
      uid: 'one',
      verified: true,
      saved: const Profile('An', 'an_mon'),
    );
    await launch(tester, api);
    await tap(tester, 'tab-camera');
    expect(keyed('camera-close'), findsOneWidget);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    api.offline = true;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(keyed('camera-close'), findsNothing);
    expect(find.text(AuthCopy.offline.vi), findsOneWidget);
    api.offline = false;
    await tap(tester, 'primary');
    expect(keyed('tab-home'), findsOneWidget);
  });
}
