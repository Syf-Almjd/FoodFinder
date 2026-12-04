import 'package:flutter/material.dart';
import 'package:foodfinder/src/presentation/Modules/Favourite/FavouritesPage.dart';

import '../presentation/Modules/Home/home.dart';

class NavigationController extends StatefulWidget {
  const NavigationController({super.key});

  @override
  State<NavigationController> createState() => _NavigationControllerState();
}

class _NavigationControllerState extends State<NavigationController> {
  int _selectedIndex = 0;
  int _favouritesVisit = 0;

  // Home stays alive so switching tabs does not reload the feed. Favourites
  // is rebuilt on every visit so it shows what was saved in the meantime.
  static const Widget _home = HomePage(isWeb: false);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          _home,
          if (_selectedIndex == 1)
            FavouritesPage(key: ValueKey(_favouritesVisit))
          else
            const SizedBox.shrink(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (int index) {
          setState(() {
            if (index == 1 && _selectedIndex != 1) _favouritesVisit++;
            _selectedIndex = index;
          });
        },
        destinations: const <NavigationDestination>[
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_border_rounded),
            selectedIcon: Icon(Icons.favorite_rounded),
            label: 'Favorites',
          ),
        ],
      ),
    );
  }
}
