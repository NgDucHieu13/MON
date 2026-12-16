import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mon/app/mon_app.dart';
import 'package:mon/demo/demo_accounts.dart';
import 'package:mon/features/auth/account.dart';
import 'package:mon/features/friends/friends.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'auth_test.dart' show tap, enter, keyed;

Future<void> startDemo(WidgetTester tester) async {
  SharedPreferences.setMockInitialValues({});
  await tester.pumpWidget(MonApp(accounts: DemoAccounts()));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'demo allows offline guest access and resets edited profile on exit',
    (tester) async {
      await startDemo(tester);
      expect(keyed('email'), findsNothing);
      expect(
        find.image(const AssetImage('assets/mon_logo.png')),
        findsOneWidget,
      );
      await tap(tester, 'enter-demo');
      expect(keyed('demo-feed'), findsOneWidget);
      await tap(tester, 'tab-profile');
      expect(keyed('open-account'), findsNothing);
      await tap(tester, 'edit-profile');
      await enter(tester, 'edit-name', 'Mai');
      await tap(tester, 'save-profile');
      expect(find.text('Mai'), findsOneWidget);
      // Let the saved message clear the bottom action.
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      await tap(tester, 'logout');
      await tap(tester, 'enter-demo');
      await tap(tester, 'tab-profile');
      expect(find.text('Minh Anh'), findsOneWidget);
    },
  );
  testWidgets('sample invitation and search work in the real demo store', (
    tester,
  ) async {
    await startDemo(tester);
    await tap(tester, 'enter-demo');
    await tap(tester, 'tab-profile');
    await tap(tester, 'open-friends');
    await tap(tester, 'friends-received');
    await tap(tester, 'friend-accept-demo-linh');
    await tap(tester, 'friend-confirm');
    expect(find.text('Khánh Linh'), findsOneWidget);
    await enter(tester, 'friend-query', '@an_mon');
    await tap(tester, 'friend-find');
    await tap(tester, 'friend-send-demo-an');
    await tap(tester, 'friend-confirm');
    expect(keyed('friend-cancel-demo-an'), findsOneWidget);
  });
  testWidgets('language switch and compact phone screen', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 568);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await startDemo(tester);
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(find.text('Try the demo'), findsOneWidget);
    await tap(tester, 'enter-demo');
    expect(keyed('demo-feed'), findsOneWidget);
  });
  test(
    'demo rejects credentials and resets friend changes after sign out',
    () async {
      final accounts = DemoAccounts();
      await expectLater(
        accounts.login('user@example.test', 'secret'),
        throwsA(AuthFailure.credentials),
      );
      await accounts.login('', '');
      final store = accounts.friendsFor(DemoAccounts.uid);
      final p = await store.find('lan_chi');
      expect(p.state, Relation.friends);
      await store.act(p, FriendAction.block);
      await expectLater(
        store.find('lan_chi'),
        throwsA(SocialFailure.unavailable),
      );
      await accounts.logout();
      await accounts.login('', '');
      final next = accounts.friendsFor(DemoAccounts.uid);
      expect((await next.find('lan_chi')).state, Relation.friends);
      await expectLater(
        accounts.updateProfile(
          DemoAccounts.initial,
          const Profile('An', 'an_mon'),
        ),
        throwsA(AuthFailure.taken),
      );
    },
  );
}
