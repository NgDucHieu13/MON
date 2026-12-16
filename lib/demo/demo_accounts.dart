import 'dart:async';

import '../features/auth/account.dart';
import '../features/friends/friends.dart';

/// A guest session is entirely in memory. No email or password is needed.
class DemoAccounts implements Accounts {
  static const uid = 'mon-demo';
  static const initial = Profile('Minh Anh', 'minh_demo', 1, 'demo:avatar');
  final _identities = StreamController<String?>.broadcast();
  Profile _profile = initial;
  DemoFriends _friends = DemoFriends(initial);
  bool _active = false;

  @override
  Stream<String?> get identities async* {
    yield _active ? uid : null;
    yield* _identities.stream;
  }

  @override
  Future<void> initialize() async {}
  @override
  String get email => '';
  @override
  Future<bool> refresh() async => _active;
  @override
  Future<Profile?> readProfile() async => _active ? _profile : null;
  @override
  DemoFriends friendsFor(String id) {
    if (!_active || id != uid) throw AuthFailure.expired;
    return _friends;
  }

  @override
  Future<bool> findUsername(String username) async => _friends.taken(username);
  @override
  Future<void> updateProfile(Profile original, Profile draft) async {
    if (!_active) throw AuthFailure.expired;
    if (!_profile.matches(original)) throw AuthFailure.changed;
    if (_friends.taken(draft.username)) throw AuthFailure.taken;
    _friends.me = _profile = draft;
  }

  @override
  Future<void> login(String email, String password) async {
    if (email.isNotEmpty || password.isNotEmpty) throw AuthFailure.credentials;
    if (_active) return;
    _active = true;
    _identities.add(uid);
  }

  @override
  Future<void> logout() async {
    _active = false;
    _profile = initial;
    _friends.close();
    _friends = DemoFriends(initial);
    _identities.add(null);
  }

  // No account-management endpoints are reachable in the offline build.
  @override
  Future<void> register(String email, String password) async =>
      throw AuthFailure.setup;
  @override
  Future<void> reset(String email, String language) async =>
      throw AuthFailure.setup;
  @override
  Future<void> sendVerification(String language) async =>
      throw AuthFailure.setup;
  @override
  Future<void> createProfile(Profile profile) async => throw AuthFailure.setup;
  @override
  Future<void> changePassword(String current, String replacement) async =>
      throw AuthFailure.setup;
  @override
  Future<bool> deletionPending() async => false;
  @override
  Future<void> requestDeletion(String password) async =>
      throw AuthFailure.setup;
  @override
  Future<void> cancelDeletion() async => throw AuthFailure.setup;
}

class DemoFriends implements FriendStore {
  DemoFriends(this.me);
  Profile me;
  static const people = {
    'demo-lan': Profile('Lan Chi', 'lan_chi', 3),
    'demo-nam': Profile('Hoài Nam', 'hoai_nam', 2),
    'demo-linh': Profile('Khánh Linh', 'khanh_linh', 4),
    'demo-ha': Profile('Thu Hà', 'thu_ha', 3),
    'demo-an': Profile('An', 'an_mon', 1),
  };
  final _states = <String, Relation>{
    'demo-lan': Relation.friends,
    'demo-nam': Relation.friends,
    'demo-linh': Relation.received,
    'demo-ha': Relation.sent,
  };
  final _reports = <String, ReportReason>{};
  final _updates = StreamController<void>.broadcast();
  void close() => _updates.close();
  bool taken(String username) =>
      people.values.any((p) => p.username == AccountInput.normalize(username));
  Relation _state(String id) => _states[id] ?? Relation.none;

  @override
  Stream<List<Peer>> watch({bool blocked = false}) async* {
    List<Peer> current() => [
      for (final item in _states.entries)
        if ((item.value == Relation.blocked) == blocked)
          Peer(item.key, people[item.key]!.username, item.value),
    ]..sort((a, b) => a.username.compareTo(b.username));
    yield current();
    yield* _updates.stream.map((_) => current());
  }

  @override
  Stream<Profile?> profile(String id) async* {
    Profile? read() => _state(id) == Relation.friends ? people[id] : null;
    yield read();
    yield* _updates.stream.map((_) => read());
  }

  @override
  Future<Peer> find(String username) async {
    if (username == me.username) throw SocialFailure.self;
    for (final item in people.entries) {
      if (item.value.username == username &&
          _state(item.key) != Relation.blocked) {
        return Peer(item.key, username, _state(item.key));
      }
    }
    throw SocialFailure.unavailable;
  }

  @override
  Future<void> act(
    Peer peer,
    FriendAction action, {
    ReportReason? reason,
  }) async {
    if (_updates.isClosed ||
        people[peer.id]?.username != peer.username ||
        _state(peer.id) != peer.state ||
        !peer.allows(action))
      throw SocialFailure.changed;
    switch (action) {
      case FriendAction.report:
        if (reason == null || _reports.containsKey(peer.id))
          throw SocialFailure.report;
        _reports[peer.id] = reason;
      case FriendAction.send:
        _states[peer.id] = Relation.sent;
      case FriendAction.accept:
        _states[peer.id] = Relation.friends;
      case FriendAction.block:
        _states[peer.id] = Relation.blocked;
      case FriendAction.cancel ||
          FriendAction.decline ||
          FriendAction.remove ||
          FriendAction.unblock:
        _states.remove(peer.id);
    }
    _updates.add(null);
  }
}
