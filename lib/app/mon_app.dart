import 'dart:async';
import 'dart:io';

import 'package:app_links/app_links.dart';
import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:material_ui/material_ui.dart';

import '../core/design/mon_theme.dart';
import '../core/l10n/auth_copy.dart';
import '../core/l10n/mon_strings.dart';
import '../demo/demo_accounts.dart';
import '../demo/demo_welcome.dart';
import '../features/auth/account.dart';
import '../features/auth/auth_screen.dart';
import '../features/auth/session.dart';
import '../features/camera/camera_gateway.dart';
import '../features/camera/photo_source.dart';
import '../features/friends/friends.dart';
import '../features/friends/friends_screen.dart';
import '../features/profile/account_screen.dart';
import '../features/profile/edit_profile_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/shell/mon_shell.dart';
import 'mon_routes.dart';
import 'mon_settings.dart';

class MonApp extends StatefulWidget {
  const MonApp({
    super.key,
    required this.accounts,
    this.photoSource,
    this.inviteLinks,
  });
  final Stream<Uri>? inviteLinks;
  final PhotoSource Function()? photoSource;
  final Accounts accounts;

  @override
  State<MonApp> createState() => _MonAppState();
}

class _MonAppState extends State<MonApp> with WidgetsBindingObserver {
  final _settings = MonSettings();
  late final Session session;
  final _navigator = GlobalKey<NavigatorState>();
  StreamSubscription<Uri>? _links;
  Peer? _pending;

  void _deliverInvite() {
    if (_pending == null || !session.ready) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !session.ready) return;
      final invite = _pending;
      final nav = _navigator.currentState;
      if (invite == null || nav == null) return;
      _pending = null;
      nav.pushNamed<void>(MonRoutes.friends, arguments: invite);
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    session = Session(widget.accounts, onPreferences: _settings.restore)
      ..start();
    session.addListener(_deliverInvite);
    final links =
        widget.inviteLinks ??
        (Platform.isAndroid || Platform.isIOS
            ? AppLinks().uriLinkStream
            : null);
    _links = links?.listen((uri) {
      final peer = Peer.invite(uri.toString());
      if (mounted && peer != null) {
        _pending = peer;
        _deliverInvite();
      }
    }, onError: (Object _) {});
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed &&
        session.signedIn &&
        session.stage != Stage.blocked) {
      session.refresh();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _links?.cancel();
    session.removeListener(_deliverInvite);
    session.dispose();
    _settings.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: Listenable.merge([_settings, session]),
    builder: (context, _) {
      final ready = session.ready;
      final demo = widget.accounts is DemoAccounts;
      return MaterialApp(
        // A new navigator discards private routes on sign-out or revocation.
        key: ValueKey(ready ? 'home-${session.userId}' : 'auth'),
        navigatorKey: ready ? _navigator : null,
        title: 'MON – Moments of Mine',
        debugShowCheckedModeBanner: false,
        theme: MonTheme.light(),
        darkTheme: MonTheme.dark(),
        themeMode: _settings.themeMode,
        locale: _settings.locale,
        supportedLocales: MonSettings.supportedLocales,
        localizationsDelegates: const [
          MonStrings.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        initialRoute: MonRoutes.shell,
        home: ready
            ? MonShell(session: session)
            : demo && session.stage != Stage.splash
            ? DemoWelcome(session: session, settings: _settings)
            : AuthScreen(
                key: ValueKey(session.stage),
                session: session,
                settings: _settings,
              ),
        onGenerateRoute: (route) {
          if (!session.ready) return null;
          if (route.name == MonRoutes.editProfile) {
            return MaterialPageRoute<void>(
              settings: route,
              builder: (_) => EditProfileScreen(session: session),
            );
          }
          if (route.name == MonRoutes.friends) {
            final uid = session.userId!;
            final store = session.accounts.friendsFor(uid);
            final me = Peer(uid, session.profile!.username);
            final invite = route.arguments;
            return MaterialPageRoute<void>(
              settings: route,
              builder: (_) => FriendsScreen(
                store: store,
                me: me,
                invite: invite is Peer ? invite : null,
              ),
            );
          }
          if (!demo && route.name == MonRoutes.account) {
            return MaterialPageRoute<void>(
              settings: route,
              builder: (_) => AccountScreen(session: session),
            );
          }
          if (route.name == MonRoutes.settings) {
            return MaterialPageRoute<void>(
              settings: route,
              builder: (_) => SettingsScreen(settings: _settings),
            );
          }
          if (route.name == MonRoutes.camera) {
            final source = widget.photoSource?.call();
            final initial = route.arguments;
            return MaterialPageRoute<PhotoDraft>(
              settings: route,
              fullscreenDialog: true,
              builder: (_) => CameraGateway(
                source: source,
                initial: initial is PhotoDraft ? initial : null,
              ),
            );
          }
          return null;
        },
        onUnknownRoute: (_) => MaterialPageRoute<void>(
          builder: (context) => Scaffold(
            appBar: AppBar(),
            body: Center(child: Text(context.label(AuthCopy.blocked))),
          ),
        ),
      );
    },
  );
}
