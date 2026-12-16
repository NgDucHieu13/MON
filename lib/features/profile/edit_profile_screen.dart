import 'package:material_ui/material_ui.dart';

import '../../core/l10n/auth_copy.dart';
import '../../core/l10n/profile_copy.dart';
import '../auth/account.dart';
import '../auth/session.dart';
import 'avatar.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({
    super.key,
    required this.session,
    this.choosePhoto = pickAvatar,
  });
  final Session session;
  final Future<String?> Function() choosePhoto;
  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final form = GlobalKey<FormState>();
  late final original = widget.session.profile!;
  late final name = TextEditingController(text: original.name);
  late final username = TextEditingController(text: original.username);
  late int icon = original.avatar;
  late String? photo = original.photo;
  bool pending = false;
  String? error;

  Profile get draft => Profile(
    name.text.trim(),
    AccountInput.normalize(username.text),
    icon,
    photo,
  );
  bool get dirty => !original.matches(draft);

  @override
  void dispose() {
    name.dispose();
    username.dispose();
    super.dispose();
  }

  Future<void> choose() async {
    setState(() {
      pending = true;
      error = null;
    });
    try {
      final picked = await widget.choosePhoto();
      if (mounted && picked != null) photo = picked;
    } catch (_) {
      if (mounted) error = context.p(ProfileCopy.photoError);
    } finally {
      if (mounted) setState(() => pending = false);
    }
  }

  Future<void> save() async {
    if (!form.currentState!.validate() || !dirty) return;
    FocusScope.of(context).unfocus();
    setState(() {
      pending = true;
      error = null;
    });
    try {
      await widget.session.updateProfile(original, draft);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.p(ProfileCopy.saved))));
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        pending = false;
        error = context.failure(e is AuthFailure ? e : AuthFailure.unknown);
      });
      if (e == AuthFailure.changed) await widget.session.refresh();
    }
  }

  Future<void> discard() async {
    if (pending || !dirty) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(ctx.p(ProfileCopy.discard)),
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(ctx.p(ProfileCopy.stay)),
          ),
          FilledButton(
            key: const ValueKey('discard'),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(ctx.p(ProfileCopy.leave)),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => PopScope<void>(
    canPop: !dirty && !pending,
    onPopInvokedWithResult: (popped, _) {
      if (!popped) discard();
    },
    child: Scaffold(
      appBar: AppBar(title: Text(context.p(ProfileCopy.edit))),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Form(
                key: form,
                onChanged: () => setState(() => error = null),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 16,
                  children: [
                    Center(child: ProfileAvatar(icon, photo, size: 104)),
                    OutlinedButton.icon(
                      key: const ValueKey('pick-photo'),
                      onPressed: pending ? null : choose,
                      icon: const Icon(Icons.add_photo_alternate_outlined),
                      label: Text(context.p(ProfileCopy.pick)),
                    ),
                    Text(
                      context.p(ProfileCopy.icons),
                      textAlign: TextAlign.center,
                    ),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 6,
                      children: [
                        for (var i = 0; i < avatarIcons.length; i++)
                          IconButton.filledTonal(
                            key: ValueKey('avatar-$i'),
                            tooltip:
                                '${context.label(AuthCopy.avatar)} ${i + 1}',
                            icon: Icon(avatarIcons[i]),
                            isSelected: photo == null && i == icon,
                            selectedIcon: Badge(
                              label: const Icon(
                                Icons.check,
                                size: 12,
                                color: Colors.white,
                              ),
                              child: Icon(avatarIcons[i]),
                            ),
                            onPressed: pending
                                ? null
                                : () => setState(() {
                                    icon = i;
                                    photo = null;
                                    error = null;
                                  }),
                          ),
                      ],
                    ),
                    TextFormField(
                      key: const ValueKey('edit-name'),
                      controller: name,
                      enabled: !pending,
                      textCapitalization: TextCapitalization.words,
                      decoration: InputDecoration(
                        labelText: context.label(AuthCopy.name),
                        border: const OutlineInputBorder(),
                        errorMaxLines: 3,
                      ),
                      validator: (s) => AccountInput.name(s ?? '')
                          ? null
                          : context.label(AuthCopy.nameError),
                    ),
                    TextFormField(
                      key: const ValueKey('edit-username'),
                      controller: username,
                      enabled: !pending,
                      autocorrect: false,
                      enableSuggestions: false,
                      decoration: InputDecoration(
                        labelText: context.label(AuthCopy.username),
                        prefixText: '@',
                        border: const OutlineInputBorder(),
                        errorMaxLines: 3,
                      ),
                      validator: (s) => AccountInput.username(s ?? '')
                          ? null
                          : context.label(AuthCopy.usernameError),
                    ),
                    if (original.username != draft.username)
                      Text(context.p(ProfileCopy.available)),
                    if (error != null)
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          error!,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      ),
                    if (pending) const LinearProgressIndicator(),
                    FilledButton(
                      key: const ValueKey('save-profile'),
                      onPressed: pending || !dirty ? null : save,
                      child: Text(context.label(AuthCopy.save)),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
