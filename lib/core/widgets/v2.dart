import 'package:material_ui/material_ui.dart';

import 'mon_icon.dart';
import 'mon_logo.dart';

extension V2Copy on BuildContext {
  String tr(String vi, String en) =>
      Localizations.localeOf(this).languageCode == 'vi' ? vi : en;
}

class V2Header extends StatelessWidget {
  const V2Header({super.key, required this.onNotifications});
  final VoidCallback onNotifications;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 5, 10, 14),
    child: Row(
      children: [
        const Expanded(
          child: Align(
            alignment: Alignment.centerLeft,
            child: MonLogo(size: 42),
          ),
        ),
        IconButton(
          key: const ValueKey('notifications'),
          tooltip: context.tr('Thông báo', 'Notifications'),
          icon: const MonIcon(Mark.bell, size: 25),
          color: Theme.of(context).colorScheme.onSurface,
          onPressed: onNotifications,
        ),
      ],
    ),
  );
}

class V2Page extends StatelessWidget {
  const V2Page({super.key, required this.children, this.padding = 16});
  final List<Widget> children;
  final double padding;
  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: EdgeInsets.fromLTRB(padding, 0, padding, 14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    ),
  );
}

class V2Title extends StatelessWidget {
  const V2Title(this.title, this.action, {super.key});
  final String title;
  final Widget action;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Semantics(
          header: true,
          child: Text(
            title,
            style: Theme.of(context).textTheme.headlineMedium
                ?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -.9),
          ),
        ),
      ),
      action,
    ],
  );
}
