import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:checkly/core/constants/strings.dart';
import 'package:checkly/core/widgets/help_tip.dart';
import 'package:checkly/features/checklist_templates/presentation/pages/new_checklist_page.dart';
import 'package:checkly/features/entries/presentation/bloc/entries/entries_bloc.dart';
import 'package:checkly/features/entries/presentation/pages/archive_page.dart';
import 'package:checkly/features/entries/presentation/pages/pending_page.dart';
import 'package:checkly/features/settings/presentation/pages/settings_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _index = 0;

  // Only the visible tab is built, so Réglages always reloads the saved name.
  static const _pages = <Widget>[
    NewChecklistPage(),
    PendingPage(),
    ArchivePage(),
    SettingsPage(),
  ];

  @override
  Widget build(BuildContext context) {
    final pendingCount = context.select<EntriesBloc, int>((b) => b.state.pending.length);

    return BlocListener<EntriesBloc, EntriesState>(
      listenWhen: (p, c) => c.message != null && p.message != c.message,
      listener: (context, state) => ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(state.message!))),
      child: Scaffold(
        body: _pages[_index],
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (i) => setState(() => _index = i),
          destinations: [
            const NavigationDestination(
              icon: HelpTip(
                message: Strings.helpNewTab,
                child: Icon(Icons.add_circle_outline),
              ),
              selectedIcon: HelpTip(
                message: Strings.helpNewTab,
                child: Icon(Icons.add_circle),
              ),
              label: Strings.newTab,
            ),
            NavigationDestination(
              icon: HelpTip(
                message: Strings.helpPendingTab,
                child: Badge(
                  isLabelVisible: pendingCount > 0,
                  label: Text('$pendingCount'),
                  child: const Icon(Icons.pending_actions_outlined),
                ),
              ),
              selectedIcon: HelpTip(
                message: Strings.helpPendingTab,
                child: Badge(
                  isLabelVisible: pendingCount > 0,
                  label: Text('$pendingCount'),
                  child: const Icon(Icons.pending_actions),
                ),
              ),
              label: Strings.pendingTab,
            ),
            const NavigationDestination(
              icon: HelpTip(
                message: Strings.helpArchiveTab,
                child: Icon(Icons.inventory_2_outlined),
              ),
              selectedIcon: HelpTip(
                message: Strings.helpArchiveTab,
                child: Icon(Icons.inventory_2),
              ),
              label: Strings.archiveTab,
            ),
            const NavigationDestination(
              icon: HelpTip(
                message: Strings.helpSettingsTab,
                child: Icon(Icons.settings_outlined),
              ),
              selectedIcon: HelpTip(
                message: Strings.helpSettingsTab,
                child: Icon(Icons.settings),
              ),
              label: Strings.settingsTab,
            ),
          ],
        ),
      ),
    );
  }
}
