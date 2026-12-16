import 'package:material_ui/material_ui.dart';

import '../../app/mon_routes.dart';
import '../../core/l10n/auth_copy.dart';
import '../../core/l10n/mon_strings.dart';
import '../../core/l10n/profile_copy.dart';
import '../../core/widgets/v2.dart';
import '../../demo/demo_accounts.dart';
import '../auth/session.dart';

import 'avatar.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.session});
  final Session session;
  @override
  Widget build(BuildContext context) {
    final p = session.profile!;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final demo = session.accounts is DemoAccounts;
    final compact = MediaQuery.sizeOf(context).height < 740;
    void route(String name) => Navigator.of(context).pushNamed<void>(name);
    Widget line(String key, IconData icon, String label, VoidCallback action) =>
        Column(
          children: [
            ListTile(
              key: ValueKey(key),
              onTap: session.busy ? null : action,
              minTileHeight: 51,
              contentPadding: EdgeInsets.zero,
              leading: Icon(icon, color: colors.onSurface, size: 26),
              minLeadingWidth: 26,
              title: Text(
                label,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
              trailing: Icon(
                Icons.chevron_right_rounded,
                color: colors.onSurfaceVariant.withValues(alpha: .55),
                size: 21,
              ),
            ),
            Divider(color: colors.outline, height: 1, thickness: .75),
          ],
        );
    return V2Page(
      padding: 20,
      children: [
        SizedBox(height: compact ? 4 : 30),
        Center(
          child: ProfileAvatar(p.avatar, p.photo, size: compact ? 98 : 128),
        ),
        const SizedBox(height: 13),
        Text(
          p.name,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
            letterSpacing: -.5,
          ),
          textAlign: TextAlign.center,
        ),
        Text(
          '@${p.username}',
          style: TextStyle(color: colors.onSurfaceVariant, fontSize: 15),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 12),
        Center(
          child: TextButton.icon(
            key: const ValueKey('edit-profile'),
            onPressed: session.busy ? null : () => route(MonRoutes.editProfile),
            style: TextButton.styleFrom(
              backgroundColor: colors.primaryContainer,
              foregroundColor: colors.onPrimaryContainer,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
              minimumSize: const Size(0, 38),
              shape: const StadiumBorder(),
            ),
            icon: const Icon(Icons.edit_outlined, size: 19),
            label: Text(context.p(ProfileCopy.edit)),
          ),
        ),
        SizedBox(height: compact ? 14 : 42),
        line(
          'open-friends',
          Icons.people_outline_rounded,
          context.t(Copy.friends),
          () => route(MonRoutes.friends),
        ),
        line(
          demo ? 'demo-account' : 'open-account',
          Icons.manage_accounts_outlined,
          context.tr('Tài khoản', 'Account'),
          () {
            if (!demo) {
              route(MonRoutes.account);
              return;
            }
            showDialog<void>(
              context: context,
              builder: (ctx) => AlertDialog(
                scrollable: true,
                title: Text(ctx.tr('Tài khoản demo', 'Demo account')),
                content: Text(
                  '@${p.username}\n\n' +
                      ctx.tr(
                        'Hồ sơ, bình luận, nhóm và lời mời chỉ được giữ trong phiên này. Đăng xuất để đặt lại dữ liệu mẫu.',
                        'Profile, comments, groups and requests are kept only for this session. Sign out to reset sample data.',
                      ),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: Text(ctx.tr('Đóng', 'Close')),
                  ),
                ],
              ),
            );
          },
        ),
        line(
          'open-settings',
          Icons.settings_outlined,
          context.t(Copy.settings),
          () => route(MonRoutes.settings),
        ),
        SizedBox(height: compact ? 8 : 36),
        Center(
          child: TextButton(
            key: const ValueKey('logout'),
            onPressed: session.busy ? null : session.logout,
            style: TextButton.styleFrom(
              foregroundColor: theme.brightness == Brightness.dark
                  ? const Color(0xffff9993)
                  : const Color(0xffdf3730),
            ),
            child: Text(
              context.label(AuthCopy.logout),
              style: const TextStyle(fontSize: 16),
            ),
          ),
        ),
      ],
    );
  }
}
