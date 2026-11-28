import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../config/themes/pal.dart';
import '../../../data/local/stores.dart';
import '../../../domain/models/FoodModel.dart';
import '../../Shared/Components.dart';
import '../../Shared/ad_banner.dart';
import '../../Shared/ui.dart';

class DetailsPage extends StatelessWidget {
  final Meal meal;

  const DetailsPage(this.meal, {super.key, this.index = 0});

  /// Kept so older callers still compile.
  final int index;

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    final ing = meal.ingredients;
    final sub = [meal.strArea, meal.strCategory]
        .where((e) => e != null && e.isNotEmpty)
        .join(' · ');
    final method = (meal.strInstructions ?? '').trim();
    final video = (meal.strYoutube ?? '').trim();
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light),
      child: Scaffold(
      body: Stack(children: [
        ListView(padding: EdgeInsets.zero, children: [
          SizedBox(
              height: 300,
              width: double.infinity,
              child: MealImage(url: meal.strMealThumb)),
          Transform.translate(
            offset: const Offset(0, -28),
            child: Container(
              decoration: BoxDecoration(
                  color: p.bg,
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(28))),
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(meal.strMeal ?? '',
                      style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                          color: p.text)),
                  const SizedBox(height: 4),
                  Text(sub, style: TextStyle(fontSize: 15, color: p.muted)),
                  const SizedBox(height: 24),
                  Row(children: [
                    Expanded(
                        child: Text('Ingredients',
                            style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                color: p.text))),
                    FilledButton(
                      style: FilledButton.styleFrom(
                          backgroundColor: p.accent,
                          foregroundColor: p.onAccent,
                          minimumSize: const Size(48, 48),
                          shape: const StadiumBorder(),
                          padding: const EdgeInsets.symmetric(horizontal: 20)),
                      onPressed: () async {
                        final n = await ShoppingStore.addMeal(meal);
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                            content: Text(n == 0
                                ? 'Already on your shopping list'
                                : 'Added $n to your shopping list')));
                      },
                      child: const Text('Add all to list',
                          style: TextStyle(
                              fontSize: 15, fontWeight: FontWeight.w700)),
                    ),
                  ]),
                  const SizedBox(height: 8),
                  for (final i in ing)
                    Container(
                      constraints: const BoxConstraints(minHeight: 48),
                      alignment: Alignment.centerLeft,
                      decoration: BoxDecoration(
                          border: Border(bottom: BorderSide(color: p.line))),
                      child: Row(children: [
                        Expanded(
                            child: Text(i.name,
                                style:
                                    TextStyle(fontSize: 16, color: p.text))),
                        const SizedBox(width: 12),
                        Text(i.measure,
                            style: TextStyle(fontSize: 15, color: p.muted)),
                      ]),
                    ),
                  if (method.isNotEmpty) ...[
                    const SizedBox(height: 28),
                    Text('Method',
                        style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: p.text)),
                    const SizedBox(height: 8),
                    Text(method,
                        style: TextStyle(
                            fontSize: 16, height: 1.55, color: p.text)),
                  ],
                  if (video.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                          minimumSize: const Size(48, 52),
                          foregroundColor: p.accent,
                          side: BorderSide(color: p.accent),
                          shape: const StadiumBorder()),
                      onPressed: () => openUrl(video),
                      icon: const Icon(Icons.play_circle_outline_rounded),
                      label: const Text('Watch how to cook it',
                          style: TextStyle(
                              fontSize: 15, fontWeight: FontWeight.w700)),
                    ),
                  ],
                  const SizedBox(height: 16),
                  const AdBanner(),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ]),
        // Dark fade under the status bar so its icons stay readable on any photo.
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: MediaQuery.of(context).padding.top + 72,
          child: const IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x99000000), Color(0x00000000)],
                ),
              ),
            ),
          ),
        ),
        Positioned(
          top: MediaQuery.of(context).padding.top + 8,
          left: 16,
          right: 16,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              RoundIconButton(
                  icon: Icons.arrow_back_rounded,
                  label: 'Back',
                  onTap: () => Navigator.of(context).pop()),
              ValueListenableBuilder<List<Meal>>(
                valueListenable: FavStore.meals,
                builder: (context, _, __) {
                  final fav = FavStore.isFav(meal);
                  return RoundIconButton(
                      icon: fav
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      color: fav ? p.accent : null,
                      label: fav ? 'Remove from saved' : 'Save meal',
                      onTap: () => FavStore.toggle(meal));
                },
              ),
            ],
          ),
        ),
      ]),
    ));
  }
}
