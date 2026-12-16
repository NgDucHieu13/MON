import 'package:material_ui/material_ui.dart';

import '../app/mon_settings.dart';
import '../core/design/mon_tokens.dart';
import '../core/widgets/mon_card.dart';
import '../features/auth/session.dart';

class DemoWelcome extends StatelessWidget {
  const DemoWelcome({super.key, required this.session, required this.settings});
  final Session session;
  final MonSettings settings;
  @override
  Widget build(BuildContext context) {
    final vi = Localizations.localeOf(context).languageCode == 'vi';
    final theme = Theme.of(context);
    final ink = theme.colorScheme.onSurface;
    Widget tip(IconData icon, String text) => Row(
      children: [
        Icon(icon, color: theme.colorScheme.onPrimaryContainer),
        const SizedBox(width: 14),
        Expanded(child: Text(text, style: theme.textTheme.bodyLarge)),
      ],
    );
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 430),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      const Text(
                        'MON.',
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 26,
                          letterSpacing: -1.2,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () =>
                            settings.setLocale(Locale(vi ? 'en' : 'vi')),
                        icon: const Icon(Icons.language),
                        label: Text(vi ? 'English' : 'Tiếng Việt'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: MonColors.mint,
                        borderRadius: BorderRadius.circular(32),
                      ),
                      child: const Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 7,
                        ),
                        child: Text(
                          'DEMO   /   0.6.0',
                          style: TextStyle(
                            color: MonColors.ink,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.4,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    vi ? 'Giữ lại một\nkhoảnh khắc.' : 'Keep a little\nmoment.',
                    style: theme.textTheme.displaySmall?.copyWith(
                      fontSize: 40,
                      height: 1.1,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -1.4,
                      color: ink,
                    ),
                  ),
                  const SizedBox(height: 24),
                  MonCard(
                    child: Column(
                      spacing: 18,
                      children: [
                        tip(
                          Icons.photo_camera_outlined,
                          vi ? 'Chụp hoặc chọn ảnh, vẽ và thêm nhãn dán.' : 'Take or choose a photo, draw and add stickers.',
                        ),
                        tip(
                          Icons.people_outline_rounded,
                          vi
                              ? 'Vào Cá nhân → Bạn bè để xem lời mời hoặc tìm @an_mon.'
                              : 'Open Profile → Friends to see a request or find @an_mon.',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),
                  FilledButton.icon(
                    key: const ValueKey('enter-demo'),
                    onPressed: session.busy
                        ? null
                        : () => session.authenticate('', '', ''),
                    icon: const Icon(Icons.arrow_forward_rounded),
                    label: Text(vi ? 'Vào bản demo' : 'Try the demo'),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    vi
                        ? 'Không cần tài khoản. Bạn bè và báo cáo đều là mô phỏng. Đăng xuất hoặc đóng hẳn ứng dụng sẽ đặt lại hồ sơ, bạn bè và ảnh nháp.'
                        : 'No account needed. Friends and reports are simulated. Signing out or closing the app resets the profile, friends and photo draft.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
