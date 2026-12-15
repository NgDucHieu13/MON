import 'package:flutter/material.dart';

import '../../app/mon_routes.dart';
import '../../core/l10n/mon_strings.dart';
import '../../core/widgets/mon_card.dart';
import '../../core/widgets/mon_page.dart';

/// PRO-01: explicit guest preview, not an authenticated profile.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MonPage(
      title: context.t(Copy.profileTitle),
      subtitle: context.t(Copy.profileSubtitle),
      children: [
        MonEmptyCard(
          icon: Icons.person_outline_rounded,
          title: context.t(Copy.profileGuest),
          description: context.t(Copy.profileGuestBody),
          action: OutlinedButton.icon(
            key: const ValueKey('open-settings'),
            icon: const Icon(Icons.settings_outlined),
            label: Text(context.t(Copy.openSettings)),
            onPressed: () => Navigator.of(context).pushNamed<void>(
              MonRoutes.settings,
            ),
          ),
        ),
      ],
    );
  }
}
