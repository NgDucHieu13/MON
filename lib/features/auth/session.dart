import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'account.dart';

enum Stage {
  splash,
  intro,
  welcome,
  login,
  register,
  reset,
  verify,
  setup,
  friends,
  widget,
  home,
  blocked,
}

class Session extends ChangeNotifier {
  Session(this.accounts, {this.onPreferences});
  final void Function(SharedPreferences)? onPreferences;
  String? get userId => _uid;
  final Accounts accounts;
  StreamSubscription<String?>? _subscription;
  SharedPreferences? _preferences;
  Stage stage = Stage.splash;
  Profile? profile;
  AuthFailure? error;
  bool busy = false;
  bool resetRequested = false;
  bool? found;
  int cooldown = 0;
  Timer? _timer;
  String? _uid;
  String? _signupLanguage;
  bool _closed = false;
  int _epoch = 0;

  bool get signedIn => _uid != null;
  bool get ready => stage == Stage.home && profile != null && signedIn;
  String get email => signedIn ? accounts.email : '';
  bool _current(int epoch) => !_closed && epoch == _epoch;

  Future<void> start() async {
    final epoch = ++_epoch;
    stage = Stage.splash;
    error = null;
    notifyListeners();
    try {
      await _subscription?.cancel();
      _preferences = await SharedPreferences.getInstance();
      if (!_current(epoch)) return;
      onPreferences?.call(_preferences!);
      await accounts.initialize();
      if (!_current(epoch)) return;
      _subscription = accounts.identities.listen(
        _identity,
        onError: (Object e) {
          if (_closed) return;
          _clear();
          stage = Stage.blocked;
          error = AuthFailure.unknown;
          notifyListeners();
        },
      );
    } catch (_) {
      if (!_current(epoch)) return;
      stage = Stage.blocked;
      error = AuthFailure.setup;
      notifyListeners();
    }
  }

  void _clear() {
    ++_epoch;
    _timer?.cancel();
    _uid = null;
    cooldown = 0;
    busy = false;
    profile = null;
    error = null;
    found = null;
    resetRequested = false;
    _signupLanguage = null;
  }

  void _identity(String? uid) {
    if (_closed) return;
    final language = _signupLanguage;
    _clear();
    _uid = uid;
    if (uid == null) {
      stage = (_preferences?.getBool('introSeen') ?? false)
          ? Stage.welcome
          : Stage.intro;
      notifyListeners();
    } else if (language != null) {
      stage = Stage.verify;
      resend(language);
    } else {
      stage = Stage.splash;
      refresh();
    }
  }

  void show(Stage next) {
    if (busy) return;
    if (stage == Stage.intro) {
      unawaited(_preferences?.setBool('introSeen', true));
    }
    error = null;
    resetRequested = false;
    found = null;
    stage = next;
    notifyListeners();
  }

  Future<void> _run(Future<void> Function(int) action) async {
    if (busy || _closed) return;
    final epoch = _epoch;
    busy = true;
    error = null;
    notifyListeners();
    try {
      await action(epoch);
    } catch (e) {
      if (!_current(epoch)) return;
      _signupLanguage = null;
      error = e is AuthFailure ? e : AuthFailure.unknown;
      if (stage == Stage.splash ||
          stage == Stage.home ||
          error == AuthFailure.expired) {
        profile = null;
        stage = Stage.blocked;
      }
    } finally {
      if (_current(epoch)) {
        busy = false;
        notifyListeners();
      }
    }
  }

  Future<void> authenticate(String email, String password, String language) =>
      _run((_) async {
        if (stage == Stage.register) {
          _signupLanguage = language;
          await accounts.register(email.trim(), password);
        } else {
          await accounts.login(email.trim(), password);
        }
      });

  Future<void> reset(String email, String language) => _run((epoch) async {
    await accounts.reset(email.trim(), language);
    if (_current(epoch)) resetRequested = true;
  });

  void resend(String language) {
    if (cooldown > 0 || stage != Stage.verify) return;
    _run((epoch) async {
      await accounts.sendVerification(language);
      if (!_current(epoch)) return;
      cooldown = 60;
      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (--cooldown == 0) timer.cancel();
        notifyListeners();
      });
    });
  }

  Future<void> refresh() => _run((epoch) async {
    final previous = stage;
    final verified = await accounts.refresh();
    if (!_current(epoch)) return;
    if (!verified) {
      profile = null;
      stage = Stage.verify;
      if (previous == Stage.verify) error = AuthFailure.unverified;
      return;
    }
    _timer?.cancel();
    cooldown = 0;
    final current = await accounts.readProfile();
    if (!_current(epoch)) return;
    profile = current;
    stage = current == null
        ? Stage.setup
        : previous == Stage.friends || previous == Stage.widget
        ? previous
        : Stage.home;
  });

  Future<void> save(Profile draft) => _run((epoch) async {
    await accounts.createProfile(draft);
    if (!_current(epoch)) return;
    final saved = await accounts.readProfile();
    if (!_current(epoch)) return;
    if (saved == null) throw AuthFailure.unknown;
    profile = saved;
    stage = Stage.friends;
  });

  Future<void> lookup(String username) => _run((epoch) async {
    found = null;
    final result = await accounts.findUsername(username);
    if (_current(epoch)) found = result;
  });

  // Recoverable editing errors stay on the active form, without locking Home.
  Future<T> _accountAction<T>(Future<T> Function() action) async {
    if (!ready || _closed) throw AuthFailure.expired;
    if (busy) throw AuthFailure.limited;
    final epoch = _epoch;
    busy = true;
    notifyListeners();
    try {
      final result = await action();
      if (!_current(epoch)) throw AuthFailure.expired;
      return result;
    } on AuthFailure catch (failure) {
      if (_current(epoch) && failure == AuthFailure.expired) {
        error = failure;
        profile = null;
        stage = Stage.blocked;
      }
      rethrow;
    } finally {
      if (_current(epoch)) {
        busy = false;
        notifyListeners();
      }
    }
  }

  Future<void> updateProfile(Profile original, Profile draft) async {
    final epoch = _epoch;
    await _accountAction(() => accounts.updateProfile(original, draft));
    if (!_current(epoch)) return;
    profile = draft;
    notifyListeners();
  }

  Future<void> changePassword(String password, String next) =>
      _accountAction(() => accounts.changePassword(password, next));

  Future<bool> deletionPending() => _accountAction(accounts.deletionPending);
  Future<void> requestDeletion(String password) =>
      _accountAction(() => accounts.requestDeletion(password));
  Future<void> cancelDeletion() => _accountAction(accounts.cancelDeletion);

  Future<void> logout() => _run((epoch) async {
    await accounts.logout();
    if (_current(epoch)) _identity(null);
  });

  @override
  void dispose() {
    _closed = true;
    _subscription?.cancel();
    _timer?.cancel();
    super.dispose();
  }
}
