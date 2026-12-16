import '../auth/account.dart';

enum Relation { none, sent, received, friends, blocked }

enum FriendAction {
  send,
  accept,
  decline,
  cancel,
  remove,
  block,
  unblock,
  report,
}

enum ReportReason { spam, abuse, impersonation, other }

enum SocialFailure implements Exception {
  unavailable,
  self,
  changed,
  invalid,
  offline,
  report,
}

class Peer {
  const Peer(this.id, this.username, [this.state = Relation.none]);
  final String id;
  final String username;
  final Relation state;

  /// Bind the handle to an account. Recycling the handle invalidates an old code.
  String get link => Uri(
    scheme: 'mon',
    host: 'friend',
    pathSegments: [id, username],
  ).toString();

  static Peer? invite(String raw) {
    if (raw.length > 192 || raw.contains('%')) return null;
    final uri = Uri.tryParse(raw.trim());
    if (uri == null ||
        uri.scheme != 'mon' ||
        uri.host != 'friend' ||
        uri.hasQuery ||
        uri.hasFragment ||
        uri.hasPort ||
        uri.userInfo.isNotEmpty ||
        uri.pathSegments.length != 2)
      return null;
    final id = uri.pathSegments.first;
    final name = uri.pathSegments.last;
    if (!RegExp(r'^[A-Za-z0-9_-]{1,128}$').hasMatch(id) ||
        !AccountInput.username(name) ||
        AccountInput.normalize(name) != name)
      return null;
    final peer = Peer(id, name);
    return peer.link == raw.trim() ? peer : null;
  }

  bool allows(FriendAction action) => switch (action) {
    FriendAction.send => state == Relation.none,
    FriendAction.accept || FriendAction.decline => state == Relation.received,
    FriendAction.cancel => state == Relation.sent,
    FriendAction.remove => state == Relation.friends,
    FriendAction.unblock => state == Relation.blocked,
    FriendAction.block || FriendAction.report => state != Relation.blocked,
  };
}

abstract interface class FriendStore {
  Stream<List<Peer>> watch({bool blocked = false});
  Stream<Profile?> profile(String id);
  Future<Peer> find(String username);
  Future<void> act(Peer peer, FriendAction action, {ReportReason? reason});
}

Future<Peer> resolveFriend(FriendStore store, String input, String uid) async {
  final raw = input.trim();
  final invite = Peer.invite(raw);
  final name =
      invite?.username ??
      AccountInput.normalize(raw.startsWith('@') ? raw.substring(1) : raw);
  if (!AccountInput.username(name)) throw SocialFailure.invalid;
  final result = await store.find(name);
  if (invite != null && result.id != invite.id) throw SocialFailure.changed;
  if (result.id == uid) throw SocialFailure.self;
  return result;
}
