import 'package:flutter/material.dart';

import '../../../config/themes/pal.dart';
import '../../../data/local/stores.dart';
import '../../../domain/models/FoodModel.dart';
import '../../Shared/ad_banner.dart';
import '../../Shared/ui.dart';
import '../Home/detailsPage.dart';

class FavouritesPage extends StatelessWidget {
  const FavouritesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return SafeArea(
      bottom: false,
      child: ValueListenableBuilder<List<Meal>>(
        valueListenable: FavStore.meals,
        builder: (context, meals, _) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
              child: ScreenTitle(
                  kicker: meals.isEmpty
                      ? 'Works offline'
                      : '${meals.length} saved, works offline',
                  first: 'Saved',
                  second: 'meals'),
            ),
            Expanded(
              child: meals.isEmpty
                  ? const EmptyState(
                      icon: Icons.favorite_border_rounded,
                      title: 'Nothing saved yet',
                      hint: 'Tap the heart on a meal to keep it here.')
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 110),
                      itemCount: meals.length + 1,
                      itemBuilder: (context, i) {
                        if (i == meals.length) return const AdBanner();
                        final m = meals[i];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Dismissible(
                            key: ValueKey('fav_${m.strMeal}'),
                            direction: DismissDirection.endToStart,
                            background: Container(
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 24),
                              decoration: BoxDecoration(
                                  color: p.line,
                                  borderRadius: BorderRadius.circular(20)),
                              child: Text('Remove',
                                  style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: p.text)),
                            ),
                            onDismissed: (_) => FavStore.toggle(m),
                            child: MealTile(
                                meal: m,
                                onTap: () => Navigator.of(context).push(
                                    MaterialPageRoute(
                                        builder: (_) => DetailsPage(m)))),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
