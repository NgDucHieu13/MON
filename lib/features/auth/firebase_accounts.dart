import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../../firebase_options.dart';
import 'account.dart';

class FirebaseAccounts implements Accounts {
  late FirebaseAuth _auth;
  late FirebaseFirestore _db;
  static const host = String.fromEnvironment('MON_EMULATOR_HOST');

  @override
  Future<void> initialize() async {
    if (host.isNotEmpty && !kDebugMode) throw AuthFailure.setup;
    final app = host.isEmpty
        ? await Firebase.initializeApp(
            options: DefaultFirebaseOptions.currentPlatform,
          )
        : await Firebase.initializeApp(demoProjectId: 'demo-mon');
    _auth = FirebaseAuth.instanceFor(app: app);
    _db = FirebaseFirestore.instanceFor(app: app);
    _db.settings = const Settings(persistenceEnabled: false);
    if (host.isNotEmpty) {
      await _auth.useAuthEmulator(host, 9099);
      _db.useFirestoreEmulator(host, 8080);
    }
  }

  User get _user => _auth.currentUser ?? (throw AuthFailure.expired);

  @override
  Stream<String?> get identities =>
      _auth.authStateChanges().map((u) => u?.uid).distinct();

  @override
  String get email => _auth.currentUser?.email ?? '';

  @override
  Future<bool> refresh() => _guard(() async {
    try {
      await _user.reload();
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') throw AuthFailure.expired;
      rethrow;
    }
    if (!_user.emailVerified) return false;
    // Firestore rules use the claim from the renewed token.
    await _user.getIdToken(true);
    return true;
  });

  @override
  Future<void> register(String email, String password) => _guard(() async {
    await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
  });

  @override
  Future<void> login(String email, String password) => _guard(() async {
    await _auth.signInWithEmailAndPassword(email: email, password: password);
  });

  @override
  Future<void> sendVerification(String language) => _guard(() async {
    await _auth.setLanguageCode(language);
    await _user.sendEmailVerification();
  });

  @override
  Future<void> reset(String email, String language) => _guard(() async {
    await _auth.setLanguageCode(language);
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      if (e.code != 'user-not-found') rethrow;
    }
  });

  @override
  Future<Profile?> readProfile() => _guard(() async {
    final data =
        (await _db
                .collection('profiles')
                .doc(_user.uid)
                .get(const GetOptions(source: Source.server)))
            .data();
    return data == null ? null : Profile.fromMap(data);
  });

  @override
  Future<void> createProfile(Profile profile) => _guard(() async {
    final uid = _user.uid;
    final index = _db.collection('usernames').doc(profile.username);
    final own = _db.collection('profiles').doc(uid);
    await _db.runTransaction<void>((tx) async {
      final existing = await tx.get(index);
      if (existing.exists) {
        if (existing.data()?['uid'] == uid)
          return; // Safe retry after lost ack.
        throw AuthFailure.taken;
      }
      tx.set(index, {'uid': uid});
      tx.set(own, profile.toMap());
    });
  });

  @override
  Future<bool> findUsername(String username) => _guard(() async {
    final result = await _db
        .collection('usernames')
        .doc(username)
        .get(const GetOptions(source: Source.server));
    return result.exists;
  });

  @override
  Future<void> updateProfile(Profile original, Profile draft) =>
      _guard(() async {
        final uid = _user.uid;
        final own = _db.collection('profiles').doc(uid);
        final handles = _db.collection('usernames');
        await _db.runTransaction<void>((tx) async {
          final latest = (await tx.get(own)).data();
          if (latest == null || !original.matches(Profile.fromMap(latest))) {
            throw AuthFailure.changed;
          }
          if (draft.username != original.username) {
            final target = handles.doc(draft.username);
            if ((await tx.get(target)).exists) throw AuthFailure.taken;
            tx.set(target, {'uid': uid});
            tx.delete(handles.doc(original.username));
          }
          tx.set(own, draft.toMap());
        });
      });

  Future<User> _confirm(String password) async {
    final user = _user;
    final credential = EmailAuthProvider.credential(
      email: user.email!,
      password: password,
    );
    await user.reauthenticateWithCredential(credential);
    if (_user.uid != user.uid) throw AuthFailure.expired;
    return user;
  }

  @override
  Future<void> changePassword(String current, String replacement) =>
      _guard(() async {
        final user = await _confirm(current);
        await user.updatePassword(replacement);
      });

  CollectionReference<Map<String, dynamic>> get _requests =>
      _db.collection('accountDeletionRequests');

  @override
  Future<bool> deletionPending() => _guard(
    () async =>
        (await _requests
                .doc(_user.uid)
                .get(const GetOptions(source: Source.server)))
            .exists,
  );

  @override
  Future<void> requestDeletion(String password) => _guard(() async {
    final user = await _confirm(password);
    await user.getIdToken(true);
    final ref = _requests.doc(user.uid);
    await _db.runTransaction<void>((tx) async {
      if (!(await tx.get(ref)).exists) {
        tx.set(ref, {
          'status': 'pending',
          'requestedAt': FieldValue.serverTimestamp(),
        });
      }
    });
  });

  @override
  Future<void> cancelDeletion() => _guard(() async {
    final ref = _requests.doc(_user.uid);
    await _db.runTransaction<void>((tx) async {
      if ((await tx.get(ref)).exists) tx.delete(ref);
    });
  });

  @override
  Future<void> logout() => _guard(_auth.signOut);

  static Future<T> _guard<T>(Future<T> Function() operation) async {
    try {
      return await operation();
    } on FirebaseException catch (e) {
      throw switch (e.code) {
        'invalid-email' => AuthFailure.invalidEmail,
        'weak-password' => AuthFailure.weak,
        'email-already-in-use' => AuthFailure.registered,
        'invalid-credential' ||
        'wrong-password' ||
        'user-not-found' => AuthFailure.credentials,
        'requires-recent-login' ||
        'user-disabled' ||
        'user-token-expired' ||
        'invalid-user-token' => AuthFailure.expired,
        'network-request-failed' ||
        'unavailable' ||
        'deadline-exceeded' => AuthFailure.offline,
        'too-many-requests' || 'resource-exhausted' => AuthFailure.limited,
        'operation-not-allowed' || 'permission-denied' => AuthFailure.setup,
        _ => AuthFailure.unknown,
      };
    }
  }
}
