import 'package:material_ui/material_ui.dart';

import '../../app/mon_routes.dart';
import '../../core/l10n/auth_copy.dart';
import '../../core/l10n/mon_strings.dart';
import '../../core/l10n/profile_copy.dart';
import '../../core/widgets/mon_card.dart';
import '../../core/widgets/mon_page.dart';
import '../../demo/demo_accounts.dart';
import '../auth/session.dart';
import 'avatar.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.session});
  final Session session;

  @override
  Widget build(BuildContext context) {
    final profile = session.profile!;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    Widget link(String id, IconData icon, String title, String route) =>
        Material(
          type: MaterialType.transparency,
          child: ListTile(
            key: ValueKey(id),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12),
            leading: Icon(icon, color: colors.onPrimaryContainer),
            title: Text(title),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: session.busy
                ? null
                : () => Navigator.of(context).pushNamed<void>(route),
          ),
        );

    return MonPage(
      title: context.t(Copy.profileTitle),
      subtitle: context.t(Copy.profileSubtitle),
      children: [
        MonCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  ProfileAvatar(profile.avatar, profile.photo),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(profile.name, style: theme.textTheme.titleLarge),
                        Text(
                          '@${profile.username}',
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                key: const ValueKey('edit-profile'),
                onPressed: session.busy
                    ? null
                    : () =>
                          Navigator.of(context)
                              .pushNamed<void>(MonRoutes.editProfile),
                icon: const Icon(Icons.edit_outlined),
                label: Text(context.p(ProfileCopy.edit)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        MonCard(
          padding: const EdgeInsets.all(4),
          child: Column(
            children: [
              link(
                'open-settings',
                Icons.settings_outlined,
                context.t(Copy.openSettings),
                MonRoutes.settings,
              ),
              const Divider(height: 1, indent: 16, endIndent: 16),
              if (session.accounts is! DemoAccounts) ...[
                link(
                  'open-account',
                  Icons.manage_accounts_outlined,
                  context.p(ProfileCopy.account),
                  MonRoutes.account,
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
              ],
              link(
                'open-friends',
                Icons.people_outline_rounded,
                context.t(Copy.friends),
                MonRoutes.friends,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          key: const ValueKey('logout'),
          icon: const Icon(Icons.logout_rounded),
          label: Text(context.label(AuthCopy.logout)),
          onPressed: session.busy ? null : session.logout,
        ),
      ],
    );
  }
}
