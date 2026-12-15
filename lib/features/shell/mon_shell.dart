import 'package:flutter/material.dart';

import '../../app/mon_routes.dart';
import '../circles/circles_screen.dart';
import '../home/home_screen.dart';
import '../memories/memories_screen.dart';
import '../profile/profile_screen.dart';
import 'mon_bottom_bar.dart';

/// The four persistent destinations plus a separate camera route.
class MonShell extends StatefulWidget {
  const MonShell({super.key});

  @override
  State<MonShell> createState() => _MonShellState();
}

class _MonShellState extends State<MonShell> {
  MonTab _selected = MonTab.home;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selected.index,
        children: const [
          HomeScreen(),
          CirclesScreen(),
          MemoriesScreen(),
          ProfileScreen(),
        ],
      ),
      bottomNavigationBar: MonBottomBar(
        selected: _selected,
        onSelect: (tab) => setState(() => _selected = tab),
        onCamera: () => Navigator.of(context).pushNamed<void>(MonRoutes.camera),
      ),
    );
  }
}
