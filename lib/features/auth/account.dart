import '../friends/friends.dart';

class Profile {
  const Profile(this.name, this.username, [this.avatar = 0, this.photo]);

  final String name;
  final String username;
  final int avatar;
  final String? photo;

  bool matches(Profile other) =>
      name == other.name &&
      username == other.username &&
      avatar == other.avatar &&
      photo == other.photo;

  Map<String, Object> toMap() => {
    'name': name,
    'username': username,
    'avatar': avatar,
    if (photo != null) 'photo': photo!,
  };

  factory Profile.fromMap(Map<String, dynamic> data) => Profile(
    data['name'] as String,
    data['username'] as String,
    data['avatar'] as int,
    data['photo'] as String?,
  );
}

abstract final class AccountInput {
  static bool email(String value) =>
      RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(value.trim());
  static String normalize(String value) => value.trim().toLowerCase();
  static bool username(String value) =>
      RegExp(r'^[a-z0-9_]{3,20}$').hasMatch(normalize(value));
  static bool name(String value) =>
      value.trim().isNotEmpty && value.trim().runes.length <= 40;
}

enum AuthFailure implements Exception {
  credentials,
  invalidEmail,
  weak,
  registered,
  taken,
  limited,
  offline,
  unverified,
  expired,
  setup,
  changed,
  unknown,
}

abstract interface class Accounts {
  FriendStore friendsFor(String uid);
  Future<void> initialize();
  Stream<String?> get identities;
  String get email;
  Future<bool> refresh();
  Future<void> register(String email, String password);
  Future<void> login(String email, String password);
  Future<void> sendVerification(String language);
  Future<void> reset(String email, String language);
  Future<Profile?> readProfile();
  Future<void> createProfile(Profile profile);
  Future<bool> findUsername(String username);
  Future<void> updateProfile(Profile original, Profile draft);
  Future<void> changePassword(String current, String replacement);
  Future<bool> deletionPending();
  Future<void> requestDeletion(String password);
  Future<void> cancelDeletion();
  Future<void> logout();
}
