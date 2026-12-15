import 'package:material_ui/material_ui.dart';

import '../../core/l10n/mon_strings.dart';
import '../../core/widgets/mon_card.dart';
import '../../core/widgets/mon_page.dart';

/// MEM-01: empty state only; no V2 Calendar or Wrapped in M01.
class MemoriesScreen extends StatelessWidget {
  const MemoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MonPage(
      title: context.t(Copy.memoriesTitle),
      subtitle: context.t(Copy.memoriesSubtitle),
      children: [
        MonEmptyCard(
          icon: Icons.photo_library_outlined,
          title: context.t(Copy.emptyMemories),
          description: context.t(Copy.emptyMemoriesBody),
        ),
      ],
    );
  }
}
