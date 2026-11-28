import 'package:flutter/material.dart';

import '../config/themes/pal.dart';
import '../data/local/stores.dart';
import '../presentation/Modules/Favourite/FavouritesPage.dart';
import '../presentation/Modules/Home/home.dart';
import '../presentation/Modules/Shopping/shopping_page.dart';

class NavigationController extends StatefulWidget {
  const NavigationController({super.key});

  @override
  State<NavigationController> createState() => _NavigationControllerState();
}

class _NavigationControllerState extends State<NavigationController> {
  int _selected = 0;

  @override
  void initState() {
    super.initState();
    FavStore.load();
    ShoppingStore.load();
  }

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return Scaffold(
      extendBody: true,
      resizeToAvoidBottomInset: false,
      body: IndexedStack(index: _selected, children: const [
        HomePage(isWeb: false),
        FavouritesPage(),
        ShoppingPage(),
      ]),
      bottomNavigationBar: SafeArea(
        child: Container(
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
              color: p.card,
              borderRadius: BorderRadius.circular(32),
              border: Border.all(color: p.line)),
          child: Row(children: [
            _Item(Icons.home_rounded, 'Home', _selected == 0,
                () => setState(() => _selected = 0)),
            _Item(Icons.favorite_rounded, 'Saved', _selected == 1,
                () => setState(() => _selected = 1)),
            _Item(Icons.checklist_rounded, 'List', _selected == 2,
                () => setState(() => _selected = 2)),
          ]),
        ),
      ),
    );
  }
}

class _Item extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _Item(this.icon, this.label, this.selected, this.onTap);

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    final fg = selected ? p.onAccent : p.muted;
    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        label: label,
        child: Material(
          color: selected ? p.accent : Colors.transparent,
          shape: const StadiumBorder(),
          child: InkWell(
            customBorder: const StadiumBorder(),
            onTap: onTap,
            child: SizedBox(
              height: 52,
              child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(icon, size: 22, color: fg),
                const SizedBox(width: 6),
                ExcludeSemantics(
                  child: Text(label,
                      style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: fg)),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
