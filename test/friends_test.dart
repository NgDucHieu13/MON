import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mon/app/mon_app.dart';
import 'package:mon/core/l10n/friend_copy.dart';
import 'package:mon/features/auth/account.dart';
import 'package:mon/features/friends/friends.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'auth_test.dart' show tap, keyed, enter;
import 'fake_accounts.dart';

const other = Peer('two', 'binh_mon');

class FakeFriends implements FriendStore {
  FakeFriends([this.state = Relation.none]);
  Relation state;
  final updates = StreamController<void>.broadcast();
  final actions = <FriendAction>[];
  ReportReason? report;
  int reads = 0;
  @override
  Stream<List<Peer>> watch({bool blocked = false}) async* {
    List<Peer> current() =>
        state != Relation.none && (state == Relation.blocked) == blocked
        ? [Peer(other.id, other.username, state)]
        : [];
    yield current();
    yield* updates.stream.map((_) => current());
  }

  @override
  Stream<Profile?> profile(String id) => Stream.value(
    state == Relation.friends ? const Profile('Bình', 'binh_new') : null,
  );
  @override
  Future<Peer> find(String username) async {
    reads++;
    if (username == 'an_mon') return const Peer('one', 'an_mon');
    if (username != other.username || state == Relation.blocked)
      throw SocialFailure.unavailable;
    return Peer(other.id, username, state);
  }

  @override
  Future<void> act(
    Peer peer,
    FriendAction action, {
    ReportReason? reason,
  }) async {
    if (state != peer.state || !peer.allows(action))
      throw SocialFailure.changed;
    actions.add(action);
    if (action == FriendAction.report) report = reason;
    state = switch (action) {
      FriendAction.send => Relation.sent,
      FriendAction.accept => Relation.friends,
      FriendAction.block => Relation.blocked,
      FriendAction.report => state,
      _ => Relation.none,
    };
    updates.add(null);
  }
}

FakeAccounts account(FakeFriends store) => FakeAccounts(
  uid: 'one',
  verified: true,
  saved: const Profile('An', 'an_mon'),
)..friendStore = store;

Future<FakeFriends> open(
  WidgetTester tester, [
  Relation state = Relation.none,
]) async {
  final store = FakeFriends(state);
  addTearDown(store.updates.close);
  await launch(tester, account(store));
  await tap(tester, 'tab-profile');
  await tap(tester, 'open-friends');
  return store;
}

void main() {
  test('QR accepts only a canonical MON invite with UID and username', () {
    expect(Peer.invite(other.link)?.id, other.id);
    for (final bad in [
      '',
      'mon://friend/two',
      'https://friend/two/bin_mean',
      'mon://friend/two/BINH',
      'mon://friend/two/%FF',
      'mon://friend/two/bin?x=1',
      'mon://friend/two/bin#other',
      'mon://user@friend/two/bin',
      'mon://friend/a/b/c',
      'mon://friend/a/ab',
    ]) {
      expect(Peer.invite(bad), isNull, reason: bad);
    }
  });
  test(
    'reject self, stale UID after rename, and non-username search',
    () async {
      final store = FakeFriends();
      addTearDown(store.updates.close);
      expect((await resolveFriend(store, '  @BINH_mon ', 'one')).id, 'two');
      await expectLater(
        resolveFriend(store, 'an_mon', 'one'),
        throwsA(SocialFailure.self),
      );
      await expectLater(
        resolveFriend(store, 'mon://friend/old/bin_h', 'one'),
        throwsA(SocialFailure.unavailable),
      );
      await expectLater(
        resolveFriend(store, 'mon://friend/old/binh_mon', 'one'),
        throwsA(SocialFailure.changed),
      );
      await expectLater(
        resolveFriend(store, 'a/b', 'one'),
        throwsA(SocialFailure.invalid),
      );
    },
  );
  test('only recipient can accept, and blocked contacts cannot send', () {
    for (final state in Relation.values) {
      final peer = Peer('two', 'binh_mon', state);
      expect(peer.allows(FriendAction.accept), state == Relation.received);
      expect(peer.allows(FriendAction.send), state == Relation.none);
      expect(peer.allows(FriendAction.cancel), state == Relation.sent);
      expect(peer.allows(FriendAction.remove), state == Relation.friends);
      expect(peer.allows(FriendAction.unblock), state == Relation.blocked);
    }
  });
  test('all actions and report reasons have Vietnamese and English labels', () {
    for (final name in [
      ...FriendAction.values.map((a) => a.name),
      ...ReportReason.values.map((a) => a.name),
    ]) {
      expect(Social.values.byName(name).vi, isNotEmpty);
    }
    for (final label in Social.values) {
      expect(label.vi.trim(), isNotEmpty);
      expect(label.en.trim(), isNotEmpty);
    }
  });
  testWidgets('find, confirm request, cancel outgoing request', (tester) async {
    final store = await open(tester);
    await enter(tester, 'friend-query', '@binh_mon');
    await tap(tester, 'friend-find');
    await tap(tester, 'friend-send-two');
    expect(store.actions, isEmpty);
    await tap(tester, 'friend-confirm');
    expect(store.state, Relation.sent);
    await tap(tester, 'friend-cancel-two');
    expect(store.state, Relation.none);
  });
  testWidgets('received request, view updated profile, confirm removal', (
    tester,
  ) async {
    final store = await open(tester, Relation.received);
    await tap(tester, 'friends-received');
    await tap(tester, 'friend-accept-two');
    await tap(tester, 'friend-confirm');
    await tap(tester, 'view-two');
    expect(find.text('Bình'), findsOneWidget);
    expect(find.text('@binh_new'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tap(tester, 'friend-remove-two');
    expect(find.textContaining('@binh_new?'), findsOneWidget);
    await tap(tester, 'friend-confirm');
    expect(store.actions, [FriendAction.accept, FriendAction.remove]);
  });
  testWidgets('decline does not grant friendship', (tester) async {
    final store = await open(tester, Relation.received);
    await tap(tester, 'friends-received');
    await tap(tester, 'friend-decline-two');
    expect(store.actions, [FriendAction.decline]);
    expect(keyed('view-two'), findsNothing);
  });
  testWidgets('report, block and unblock without restoring the friendship', (
    tester,
  ) async {
    final store = await open(tester, Relation.friends);
    await tap(tester, 'friend-more-two');
    await tester.tap(find.text(Social.report.vi));
    await tester.pumpAndSettle();
    await tap(tester, 'reason-spam');
    expect(store.report, ReportReason.spam);
    await tap(tester, 'friend-more-two');
    await tester.tap(find.text(Social.block.vi));
    await tester.pumpAndSettle();
    await tap(tester, 'friend-confirm');
    expect(store.state, Relation.blocked);
    await tap(tester, 'friend-unblock-two');
    await tap(tester, 'friend-confirm');
    expect(store.state, Relation.none);
  });
  testWidgets('own QR contains account link and does not send anything', (
    tester,
  ) async {
    final store = await open(tester);
    await tap(tester, 'my-qr');
    expect(find.byType(QrImageView), findsOneWidget);
    expect(find.text('mon://friend/one/an_mon'), findsOneWidget);
    expect(store.actions, isEmpty);
  });
  testWidgets('defer incoming link until signed in and wait for confirmation', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'introSeen': true});
    final links = StreamController<Uri>();
    final store = FakeFriends();
    final api = account(store)..uid = null;
    addTearDown(api.dispose);
    addTearDown(store.updates.close);
    addTearDown(links.close);
    await tester.pumpWidget(MonApp(accounts: api, inviteLinks: links.stream));
    await tester.pumpAndSettle();
    links.add(Uri.parse(other.link));
    await tester.pumpAndSettle();
    expect(store.reads, 0);
    await api.login('an@example.test', 'password');
    await tester.pumpAndSettle();
    expect(keyed('friend-send-two'), findsOneWidget);
    expect(store.actions, isEmpty);
    await api.logout();
    await tester.pumpAndSettle();
    expect(keyed('friend-send-two'), findsNothing);
  });
}
