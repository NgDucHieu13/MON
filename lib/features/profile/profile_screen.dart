import 'package:material_ui/material_ui.dart';

import '../../app/mon_routes.dart';
import '../../core/l10n/auth_copy.dart';
import '../../core/l10n/mon_strings.dart';
import '../../core/widgets/mon_card.dart';
import '../../core/widgets/mon_page.dart';
import '../auth/session.dart';

const avatarIcons = [
  Icons.person_outline_rounded,
  Icons.wb_sunny_outlined,
  Icons.nightlight_outlined,
  Icons.local_florist_outlined,
  Icons.pets_outlined,
];

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.session});
  final Session session;

  @override
  Widget build(BuildContext context) {
    final profile = session.profile!;
    return MonPage(
      title: context.t(Copy.profileTitle),
      subtitle: context.t(Copy.profileSubtitle),
      children: [
        MonEmptyCard(
          icon: avatarIcons[profile.avatar],
          title: profile.name,
          description: '@${profile.username}',
          action: OutlinedButton.icon(
            key: const ValueKey('open-settings'),
            icon: const Icon(Icons.settings_outlined),
            label: Text(context.t(Copy.openSettings)),
            onPressed: () =>
                Navigator.of(context).pushNamed<void>(MonRoutes.settings),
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
