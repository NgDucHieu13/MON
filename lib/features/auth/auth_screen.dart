import 'package:material_ui/material_ui.dart';

import '../../app/mon_settings.dart';
import '../../core/design/mon_tokens.dart';
import '../../core/l10n/auth_copy.dart';
import '../../core/l10n/mon_strings.dart';
import '../profile/avatar.dart';
import 'account.dart';
import 'intro_art.dart';
import 'session.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key, required this.session, required this.settings});
  final Session session;
  final MonSettings settings;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final form = GlobalKey<FormState>();
  final email = TextEditingController();
  final password = TextEditingController();
  final name = TextEditingController();
  final username = TextEditingController();
  int intro = 0;
  int avatar = 0;
  bool accepted = false;
  bool obscure = true;
  String? query;

  Session get session => widget.session;
  Stage get stage => session.stage;
  String get language => widget.settings.locale.languageCode;
  String t(AuthCopy key) => context.label(key);
  ThemeData get theme => Theme.of(context);
  bool get hasBack =>
      [Stage.login, Stage.register, Stage.reset].contains(stage) ||
      (stage == Stage.intro && intro > 0);

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    name.dispose();
    username.dispose();
    super.dispose();
  }

  void back() {
    if (session.busy) return;
    if (stage == Stage.intro) {
      setState(() => intro--);
    } else {
      session.show(stage == Stage.reset ? Stage.login : Stage.welcome);
    }
  }

  Widget primary(AuthCopy label, VoidCallback? action) => FilledButton(
    key: const ValueKey('primary'),
    onPressed: session.busy ? null : action,
    child: Text(t(label), textAlign: TextAlign.center),
  );

  Widget secondary(String key, String label, VoidCallback? action) =>
      TextButton(
        key: ValueKey(key),
        style: TextButton.styleFrom(
          minimumSize: const Size(0, 48),
          foregroundColor: theme.colorScheme.onPrimaryContainer,
        ),
        onPressed: session.busy ? null : action,
        child: Text(label),
      );

  Widget title(AuthCopy label) => Semantics(
    header: true,
    child: Text(t(label), style: theme.textTheme.headlineMedium),
  );

  Widget detail(String text) => Text(
    text,
    style: theme.textTheme.bodyLarge?.copyWith(
      height: 1.45,
      color: theme.colorScheme.onSurfaceVariant,
    ),
  );

  Widget field(
    String key,
    AuthCopy label,
    TextEditingController controller,
    AuthCopy? Function(String) validate, {
    bool secret = false,
    bool isEmail = false,
    String? hint,
  }) {
    return TextFormField(
      key: ValueKey(key),
      controller: controller,
      enabled: !session.busy,
      keyboardType: isEmail ? TextInputType.emailAddress : TextInputType.text,
      autocorrect: false,
      enableSuggestions: !secret,
      obscureText: secret && obscure,
      autofillHints: hint == null ? null : [hint],
      onChanged: key == 'username' && stage == Stage.friends
          ? (_) => setState(() => query = null)
          : null,
      validator: (value) {
        final problem = validate(value ?? '');
        return problem == null ? null : t(problem);
      },
      decoration: InputDecoration(
        labelText: t(label),
        errorMaxLines: 4,
        helperMaxLines: 3,
        helperText: key == 'username' && stage == Stage.setup
            ? t(AuthCopy.usernameError)
            : null,
        prefixText: key == 'username' ? '@' : null,
        filled: true,
        fillColor: theme.colorScheme.surface,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
        suffixIcon: secret
            ? IconButton(
                tooltip: t(obscure ? AuthCopy.reveal : AuthCopy.hide),
                icon: Icon(
                  obscure
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
                onPressed: () => setState(() => obscure = !obscure),
              )
            : null,
      ),
    );
  }

  Widget get handleField => field(
    'username',
    AuthCopy.username,
    username,
    (value) => AccountInput.username(value) ? null : AuthCopy.usernameError,
  );

  List<Widget> introduction() {
    const titles = [
      AuthCopy.introWidget,
      AuthCopy.introDual,
      AuthCopy.introCircle,
    ];
    const bodies = [
      AuthCopy.bodyWidget,
      AuthCopy.bodyDual,
      AuthCopy.bodyCircle,
    ];
    return [
      AnimatedSwitcher(
        duration: const Duration(milliseconds: 220),
        child: IntroArt(intro, key: ValueKey(intro)),
      ),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (int i = 0; i < 3; i++)
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              margin: const EdgeInsets.all(3),
              height: 7,
              width: intro == i ? 24 : 7,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(9),
                color: intro == i
                    ? theme.colorScheme.onPrimaryContainer
                    : theme.colorScheme.outline,
              ),
            ),
        ],
      ),
      title(titles[intro]),
      detail(t(bodies[intro])),
      primary(AuthCopy.next, () {
        if (intro == 2) {
          session.show(Stage.welcome);
        } else {
          setState(() => intro++);
        }
      }),
      secondary('skip', t(AuthCopy.skip), () => session.show(Stage.welcome)),
    ];
  }

  List<Widget> welcome() => [
    const IntroArt(1),
    title(AuthCopy.tagline),
    Wrap(
      spacing: 8,
      children: [
        for (final locale in MonSettings.supportedLocales)
          ChoiceChip(
            key: ValueKey('welcome-${locale.languageCode}'),
            selected: widget.settings.locale == locale,
            label: Text(
              context.t(
                locale.languageCode == 'vi' ? Copy.vietnamese : Copy.english,
              ),
            ),
            onSelected: (_) => widget.settings.setLocale(locale),
          ),
      ],
    ),
    primary(AuthCopy.login, () => session.show(Stage.login)),
    OutlinedButton(
      key: const ValueKey('register'),
      onPressed: () => session.show(Stage.register),
      child: Text(t(AuthCopy.register)),
    ),
  ];

  List<Widget> credentials() {
    final signup = stage == Stage.register;
    final reset = stage == Stage.reset;
    final heading = signup
        ? AuthCopy.register
        : reset
        ? AuthCopy.resetTitle
        : AuthCopy.login;
    if (reset && session.resetRequested) {
      return [
        title(heading),
        detail(t(AuthCopy.sentReset)),
        primary(AuthCopy.login, back),
      ];
    }
    return [
      title(heading),
      detail(
        t(
          signup
              ? AuthCopy.registerBody
              : reset
              ? AuthCopy.resetBody
              : AuthCopy.loginBody,
        ),
      ),
      field(
        'email',
        AuthCopy.email,
        email,
        (s) => AccountInput.email(s) ? null : AuthCopy.invalidEmail,
        isEmail: true,
        hint: AutofillHints.email,
      ),
      if (!reset)
        field(
          'password',
          AuthCopy.password,
          password,
          (s) => signup && s.length < 8
              ? AuthCopy.weak
              : s.isEmpty
              ? AuthCopy.required
              : null,
          secret: true,
          hint: signup ? AutofillHints.newPassword : AutofillHints.password,
        ),
      if (signup) ...[
        CheckboxListTile(
          key: const ValueKey('accept'),
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          value: accepted,
          title: Text(t(AuthCopy.accept)),
          onChanged: session.busy ? null : (v) => setState(() => accepted = v!),
        ),
        secondary('policy', t(AuthCopy.policy), () {
          showDialog<void>(
            context: context,
            builder: (ctx) => AlertDialog(
              title: Text(t(AuthCopy.policy)),
              scrollable: true,
              content: Text(t(AuthCopy.notice)),
              actions: [
                OutlinedButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: Text(MaterialLocalizations.of(ctx).closeButtonLabel),
                ),
              ],
            ),
          );
        }),
      ],
      primary(
        reset ? AuthCopy.sendReset : heading,
        signup && !accepted
            ? null
            : () {
                if (!form.currentState!.validate()) return;
                FocusScope.of(context).unfocus();
                if (reset) {
                  session.reset(email.text, language);
                } else {
                  session.authenticate(email.text, password.text, language);
                }
              },
      ),
      if (stage == Stage.login)
        secondary(
          'forgot',
          t(AuthCopy.forgot),
          () => session.show(Stage.reset),
        ),
    ];
  }

  List<Widget> profile() => [
    title(AuthCopy.setupTitle),
    detail(t(AuthCopy.setupBody)),
    field(
      'name',
      AuthCopy.name,
      name,
      (s) => AccountInput.name(s) ? null : AuthCopy.nameError,
    ),
    handleField,
    Text(t(AuthCopy.avatar)),
    Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (int i = 0; i < avatarIcons.length; i++)
          IconButton.filledTonal(
            tooltip: '${t(AuthCopy.avatar)} ${i + 1}',
            isSelected: avatar == i,
            icon: Icon(avatarIcons[i]),
            selectedIcon: Badge(
              label: const Icon(Icons.check, size: 12, color: Colors.white),
              child: Icon(avatarIcons[i]),
            ),
            onPressed: session.busy ? null : () => setState(() => avatar = i),
          ),
      ],
    ),
    primary(AuthCopy.save, () {
      if (!form.currentState!.validate()) return;
      session.save(
        Profile(
          name.text.trim(),
          AccountInput.normalize(username.text),
          avatar,
        ),
      );
    }),
  ];

  List<Widget> friends() => [
    title(AuthCopy.friends),
    detail(t(AuthCopy.friendsBody)),
    handleField,
    if (query != null && !session.busy && session.error == null)
      detail(
        query == session.profile!.username
            ? t(AuthCopy.own)
            : session.found == true
            ? '${t(AuthCopy.found)} @$query'
            : t(AuthCopy.missing),
      ),
    primary(AuthCopy.search, () {
      if (!form.currentState!.validate()) return;
      setState(() => query = AccountInput.normalize(username.text));
      if (query != session.profile!.username) session.lookup(query!);
    }),
    secondary(
      'skip',
      t(query == null ? AuthCopy.skip : AuthCopy.next),
      () => session.show(Stage.widget),
    ),
  ];

  List<Widget> content() => switch (stage) {
    Stage.intro => introduction(),
    Stage.welcome => welcome(),
    Stage.login || Stage.register || Stage.reset => credentials(),
    Stage.setup => profile(),
    Stage.friends => friends(),
    Stage.verify => [
      const Icon(Icons.mark_email_unread_outlined, size: 72),
      title(AuthCopy.verify),
      Text(session.email, style: theme.textTheme.titleMedium),
      detail(t(AuthCopy.verifyBody)),
      primary(AuthCopy.check, session.refresh),
      secondary(
        'resend',
        session.cooldown == 0
            ? t(AuthCopy.resend)
            : '${t(AuthCopy.sent)} ${session.cooldown}s',
        session.cooldown == 0 ? () => session.resend(language) : null,
      ),
    ],
    Stage.widget => [
      const IntroArt(0),
      title(AuthCopy.widget),
      detail(t(AuthCopy.guide)),
      primary(AuthCopy.home, () => session.show(Stage.home)),
      secondary('skip', t(AuthCopy.later), () => session.show(Stage.home)),
    ],
    Stage.blocked => [
      title(AuthCopy.blocked),
      primary(
        AuthCopy.retry,
        session.signedIn ? session.refresh : session.start,
      ),
    ],
    Stage.home || Stage.splash => [],
  };

  @override
  Widget build(BuildContext context) {
    final logo = Text(
      'MON.',
      style: theme.textTheme.headlineLarge?.copyWith(
        letterSpacing: -1.6,
        color: theme.colorScheme.onPrimaryContainer,
      ),
    );
    if (stage == Stage.splash) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              logo,
              const SizedBox(height: 20),
              const CircularProgressIndicator(),
            ],
          ),
        ),
      );
    }
    return PopScope<void>(
      canPop: !hasBack,
      onPopInvokedWithResult: (popped, _) {
        if (!popped && hasBack) back();
      },
      child: Scaffold(
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.all(MonSpace.page),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Form(
                  key: form,
                  child: AutofillGroup(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: MonSpace.md,
                      children: [
                        Row(
                          children: [
                            if (hasBack)
                              BackButton(
                                key: const ValueKey('back'),
                                onPressed: back,
                              ),
                            Flexible(child: logo),
                          ],
                        ),
                        ...content(),
                        if (session.busy) const LinearProgressIndicator(),
                        if (session.error != null)
                          Semantics(
                            liveRegion: true,
                            child: Text(
                              context.failure(session.error!),
                              style: TextStyle(color: theme.colorScheme.error),
                            ),
                          ),
                        if (session.signedIn)
                          secondary(
                            'logout',
                            t(AuthCopy.logout),
                            session.logout,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
