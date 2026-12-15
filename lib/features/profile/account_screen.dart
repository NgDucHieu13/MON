import 'package:material_ui/material_ui.dart';

import '../../core/l10n/auth_copy.dart';
import '../../core/l10n/profile_copy.dart';
import '../../core/widgets/mon_card.dart';
import '../auth/account.dart';
import '../auth/session.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key, required this.session});
  final Session session;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    Widget action(bool deletion) => ListTile(
      key: ValueKey(deletion ? 'open-deletion' : 'open-password'),
      contentPadding: EdgeInsets.zero,
      leading: Icon(deletion ? Icons.delete_outline : Icons.lock_outline),
      title: Text(
        context.p(deletion ? ProfileCopy.delete : ProfileCopy.password),
      ),
      trailing: const Icon(Icons.chevron_right_rounded),
      textColor: deletion
          ? theme.colorScheme.error
          : theme.colorScheme.onSurface,
      onTap: () => Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (_) => _AccountForm(session: session, deletion: deletion),
        ),
      ),
    );
    return Scaffold(
      appBar: AppBar(title: Text(context.p(ProfileCopy.account))),
      body: _Body(
        children: [
          MonCard(
            color: theme.colorScheme.secondaryContainer,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8,
              children: [
                Row(
                  children: [
                    const Icon(Icons.verified_outlined),
                    const SizedBox(width: 8),
                    Expanded(child: Text(context.p(ProfileCopy.verified))),
                  ],
                ),
                Text(session.email, style: theme.textTheme.titleMedium),
              ],
            ),
          ),
          action(false),
          MonCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8,
              children: [
                Text(
                  context.p(ProfileCopy.privacy),
                  style: theme.textTheme.titleMedium,
                ),
                Text(context.p(ProfileCopy.privacyBody)),
              ],
            ),
          ),
          action(true),
          OutlinedButton.icon(
            key: const ValueKey('account-logout'),
            onPressed: session.logout,
            icon: const Icon(Icons.logout),
            label: Text(context.label(AuthCopy.logout)),
          ),
        ],
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.children});
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => SafeArea(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 16,
            children: children,
          ),
        ),
      ),
    ),
  );
}

class _AccountForm extends StatefulWidget {
  const _AccountForm({required this.session, required this.deletion});
  final Session session;
  final bool deletion;
  @override
  State<_AccountForm> createState() => _AccountFormState();
}

class _AccountFormState extends State<_AccountForm> {
  final form = GlobalKey<FormState>();
  final password = TextEditingController();
  final replacement = TextEditingController();
  final confirm = TextEditingController();
  bool accepted = false;
  bool busy = false;
  bool? requested;
  AuthFailure? error;

  @override
  void initState() {
    super.initState();
    if (widget.deletion) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) loadStatus();
      });
    }
  }

  @override
  void dispose() {
    password.dispose();
    replacement.dispose();
    confirm.dispose();
    super.dispose();
  }

  Future<void> perform(Future<void> Function() task) async {
    if (busy) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await task();
    } catch (e) {
      error = e is AuthFailure ? e : AuthFailure.unknown;
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> loadStatus() => perform(() async {
    requested = await widget.session.deletionPending();
  });

  void finish(ProfileCopy message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(context.p(message))));
    Navigator.pop(context);
  }

  Future<void> submit() async {
    if (!form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    await perform(() async {
      if (widget.deletion) {
        if (requested == true) {
          await widget.session.cancelDeletion();
          finish(ProfileCopy.cancelled);
        } else if (accepted && requested == false) {
          await widget.session.requestDeletion(password.text);
          if (!mounted) return;
          password.clear();
          requested = true;
          accepted = false;
        }
      } else {
        await widget.session.changePassword(password.text, replacement.text);
        finish(ProfileCopy.changed);
      }
    });
  }

  Widget secret(ProfileCopy field, TextEditingController controller) =>
      TextFormField(
        key: ValueKey(field.name),
        controller: controller,
        enabled: !busy,
        obscureText: true,
        autocorrect: false,
        enableSuggestions: false,
        autofillHints: [
          field == ProfileCopy.current
              ? AutofillHints.password
              : AutofillHints.newPassword,
        ],
        decoration: InputDecoration(
          labelText: context.p(field),
          border: const OutlineInputBorder(),
          errorMaxLines: 4,
        ),
        validator: (value) {
          if (value == null || value.isEmpty)
            return context.label(AuthCopy.required);
          if (field == ProfileCopy.replacement) {
            if (value.length < 8) return context.label(AuthCopy.weak);
            if (value == password.text) return context.p(ProfileCopy.same);
          }
          if (field == ProfileCopy.repeat && value != replacement.text) {
            return context.p(ProfileCopy.mismatch);
          }
          return null;
        },
      );

  @override
  Widget build(BuildContext context) {
    final deletion = widget.deletion;
    final theme = Theme.of(context);
    return PopScope<void>(
      canPop: !busy,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            context.p(deletion ? ProfileCopy.delete : ProfileCopy.password),
          ),
        ),
        body: Form(
          key: form,
          child: _Body(
            children: [
              Text(widget.session.email, style: theme.textTheme.titleMedium),
              if (deletion) Text(context.p(ProfileCopy.explanation)),
              if (requested == true)
                MonCard(
                  color: theme.colorScheme.secondaryContainer,
                  child: Text(
                    context.p(ProfileCopy.pending),
                    style: theme.textTheme.titleMedium,
                  ),
                ),
              if (!deletion || requested == false)
                secret(ProfileCopy.current, password),
              if (!deletion) ...[
                secret(ProfileCopy.replacement, replacement),
                secret(ProfileCopy.repeat, confirm),
              ] else if (requested == false)
                CheckboxListTile(
                  key: const ValueKey('confirm-delete'),
                  value: accepted,
                  title: Text(context.p(ProfileCopy.confirm)),
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  onChanged: busy
                      ? null
                      : (value) => setState(() => accepted = value!),
                ),
              if (error != null)
                Semantics(
                  liveRegion: true,
                  child: Text(
                    context.failure(error!),
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                ),
              if (busy) const LinearProgressIndicator(),
              if (deletion && requested == null) ...[
                if (!busy && error != null)
                  OutlinedButton(
                    onPressed: loadStatus,
                    child: Text(context.label(AuthCopy.retry)),
                  ),
              ] else
                FilledButton(
                  key: const ValueKey('submit-account'),
                  style: deletion && requested == false
                      ? FilledButton.styleFrom(
                          backgroundColor: theme.colorScheme.error,
                          foregroundColor: theme.colorScheme.onError,
                        )
                      : null,
                  onPressed:
                      busy || (deletion && requested == false && !accepted)
                      ? null
                      : submit,
                  child: Text(
                    context.p(
                      !deletion
                          ? ProfileCopy.password
                          : requested == true
                          ? ProfileCopy.cancel
                          : ProfileCopy.submit,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
