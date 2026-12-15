import 'package:material_ui/material_ui.dart';

import '../../core/l10n/mon_strings.dart';
import '../../core/widgets/mon_card.dart';
import '../../core/widgets/mon_page.dart';

/// CIR-01: no membership queries or mutations in M01.
class CirclesScreen extends StatelessWidget {
  const CirclesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MonPage(
      eyebrow: context.t(Copy.privateLabel),
      title: context.t(Copy.circlesTitle),
      subtitle: context.t(Copy.circlesSubtitle),
      children: [
        MonEmptyCard(
          icon: Icons.group_outlined,
          title: context.t(Copy.emptyCircles),
          description: context.t(Copy.emptyCirclesBody),
        ),
      ],
    );
  }
}
