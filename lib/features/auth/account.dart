class Profile {
  const Profile(this.name, this.username, [this.avatar = 0]);

  final String name;
  final String username;
  final int avatar;

  Map<String, Object> toMap() => {
    'name': name,
    'username': username,
    'avatar': avatar,
  };

  factory Profile.fromMap(Map<String, dynamic> data) => Profile(
    data['name'] as String,
    data['username'] as String,
    data['avatar'] as int,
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
  unknown,
}

abstract interface class Accounts {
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
  Future<void> logout();
}
