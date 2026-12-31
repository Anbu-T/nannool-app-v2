import 'package:flutter/material.dart';

import '../state/app_state.dart';
import 'browse_screen.dart';
import 'favorites_screen.dart';
import 'practice_screen.dart';
import 'search_screen.dart';
import 'settings_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.appState});

  final AppState appState;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final screens = [
      BrowseScreen(appState: widget.appState),
      SearchScreen(appState: widget.appState),
      PracticeScreen(appState: widget.appState),
      FavoritesScreen(appState: widget.appState),
      SettingsScreen(appState: widget.appState),
    ];

    return PopScope(
      canPop: _index == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _index != 0) {
          setState(() => _index = 0);
        }
      },
      child: Scaffold(
        body: IndexedStack(index: _index, children: screens),
        bottomNavigationBar: ListenableBuilder(
          listenable: widget.appState,
          builder: (context, _) {
            final due = widget.appState.dueCards.length;
            return NavigationBar(
              selectedIndex: _index,
              onDestinationSelected: (i) => setState(() => _index = i),
              destinations: [
                const NavigationDestination(
                  icon: Icon(Icons.menu_book_outlined),
                  selectedIcon: Icon(Icons.menu_book),
                  label: 'நூல்',
                ),
                const NavigationDestination(
                  icon: Icon(Icons.search),
                  label: 'தேடல்',
                ),
                NavigationDestination(
                  icon: Badge(
                    isLabelVisible: due > 0,
                    label: Text('$due'),
                    child: const Icon(Icons.quiz_outlined),
                  ),
                  selectedIcon: Badge(
                    isLabelVisible: due > 0,
                    label: Text('$due'),
                    child: const Icon(Icons.quiz),
                  ),
                  label: 'பயிற்சி',
                ),
                const NavigationDestination(
                  icon: Icon(Icons.star_outline),
                  selectedIcon: Icon(Icons.star),
                  label: 'பிடித்தவை',
                ),
                const NavigationDestination(
                  icon: Icon(Icons.settings_outlined),
                  selectedIcon: Icon(Icons.settings),
                  label: 'அமைப்பு',
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
