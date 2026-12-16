import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mon/app/mon_app.dart';
import 'package:mon/features/auth/account.dart';
import 'package:mon/features/friends/friends.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeAccounts implements Accounts {
  FakeAccounts({this.uid, this.verified = false, this.saved});
  FriendStore? friendStore;
  @override
  FriendStore friendsFor(String uid) =>
      friendStore ?? (throw StateError('No test store'));
  String? uid;
  bool verified;
  Profile? saved;
  int verificationCount = 0;
  String? resetEmail;
  bool offline = false;
  bool broken = false;
  final _events = StreamController<String?>.broadcast();

  @override
  String email = 'mon@example.test';

  @override
  Future<void> initialize() async {
    if (broken) throw AuthFailure.setup;
  }

  @override
  Stream<String?> get identities async* {
    yield uid;
    yield* _events.stream;
  }

  @override
  Future<bool> refresh() async {
    if (offline) throw AuthFailure.offline;
    return verified;
  }

  @override
  Future<void> register(String email, String password) async {
    this.email = email;
    _events.add(uid = 'one');
  }

  @override
  Future<void> login(String email, String password) async {
    if (password != this.password) throw AuthFailure.credentials;
    await register(email, password);
  }

  @override
  Future<void> sendVerification(String language) async {
    verificationCount++;
  }

  @override
  Future<void> reset(String email, String language) async {
    resetEmail = email;
  }

  @override
  Future<Profile?> readProfile() async => saved;

  @override
  Future<void> createProfile(Profile profile) async {
    if (profile.username == 'taken') throw AuthFailure.taken;
    saved = profile;
  }

  @override
  Future<bool> findUsername(String username) async => username == 'taken';

  bool pending = false;
  String password = 'password';

  @override
  Future<void> updateProfile(Profile original, Profile draft) async {
    if (offline) throw AuthFailure.offline;
    if (saved?.matches(original) != true) throw AuthFailure.changed;
    if (draft.username == 'taken') throw AuthFailure.taken;
    saved = draft;
  }

  @override
  Future<void> changePassword(String current, String replacement) async {
    if (current != password) throw AuthFailure.credentials;
    password = replacement;
  }

  @override
  Future<bool> deletionPending() async {
    if (offline) throw AuthFailure.offline;
    return pending;
  }

  @override
  Future<void> requestDeletion(String password) async {
    if (password != this.password) throw AuthFailure.credentials;
    pending = true;
  }

  @override
  Future<void> cancelDeletion() async {
    pending = false;
  }

  @override
  Future<void> logout() async {
    _events.add(uid = null);
  }

  Future<void> dispose() => _events.close();
}

Future<void> launch(
  WidgetTester tester,
  FakeAccounts api, {
  bool introSeen = true,
}) async {
  SharedPreferences.setMockInitialValues({'introSeen': introSeen});
  addTearDown(api.dispose);
  await tester.pumpWidget(MonApp(accounts: api));
  await tester.pumpAndSettle();
}

Future<void> launchHome(WidgetTester tester) => launch(
  tester,
  FakeAccounts(
    uid: 'one',
    verified: true,
    saved: const Profile('An', 'an_mon'),
  ),
);
