import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../config/themes/pal.dart';
import '../../data/local/image_cache.dart';
import '../../data/local/stores.dart';
import '../../domain/models/FoodModel.dart';

/// Round 48 dp icon button used for back, heart and menu actions.
class RoundIconButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;
  const RoundIconButton(
      {super.key,
      required this.icon,
      required this.label,
      required this.onTap,
      this.color});

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: p.card.withOpacity(0.92),
        shape: CircleBorder(side: BorderSide(color: p.line)),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
              width: 48,
              height: 48,
              child: Icon(icon, size: 24, color: color ?? p.text)),
        ),
      ),
    );
  }
}

/// Photo with a calm placeholder while loading and when offline.
class MealImage extends StatelessWidget {
  final String? url;
  final double? width, height;
  final double radius;
  const MealImage(
      {super.key, required this.url, this.width, this.height, this.radius = 0});

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    Widget ph() => Container(
        width: width,
        height: height,
        color: p.line,
        child: Icon(Icons.restaurant_rounded, color: p.muted, size: 28));
    final u = url;
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: (u == null || u.isEmpty)
          ? ph()
          : (MealImageCache.enabled
              ? CachedNetworkImage(
                  imageUrl: u,
                  cacheManager: MealImageCache.manager,
                  width: width,
                  height: height,
                  fit: BoxFit.cover,
                  fadeInDuration: const Duration(milliseconds: 150),
                  placeholder: (_, __) => ph(),
                  errorWidget: (_, __, ___) => ph())
              : Image.network(u,
                  width: width,
                  height: height,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => ph(),
                  loadingBuilder: (c, child, prog) =>
                      prog == null ? child : ph())),
    );
  }
}

/// A meal row: photo, name, area and category, and a heart.
class MealTile extends StatelessWidget {
  final Meal meal;
  final VoidCallback onTap;
  const MealTile({super.key, required this.meal, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    final sub = [meal.strArea, meal.strCategory]
        .where((e) => e != null && e.isNotEmpty)
        .join(' · ');
    return Material(
      color: p.card,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
              border: Border.all(color: p.line),
              borderRadius: BorderRadius.circular(20)),
          padding: const EdgeInsets.all(10),
          child: Row(children: [
            MealImage(url: meal.strMealThumb, width: 76, height: 76, radius: 16),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(meal.strMeal ?? '',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: p.text)),
                  const SizedBox(height: 4),
                  Text(sub,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 14, color: p.muted)),
                ],
              ),
            ),
            FavHeart(meal: meal),
          ]),
        ),
      ),
    );
  }
}

/// Heart that follows the saved state of a meal.
class FavHeart extends StatelessWidget {
  final Meal meal;
  const FavHeart({super.key, required this.meal});

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return ValueListenableBuilder<List<Meal>>(
      valueListenable: FavStore.meals,
      builder: (context, _, __) {
        final fav = FavStore.isFav(meal);
        return IconButton(
          tooltip: fav ? 'Remove from saved' : 'Save meal',
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          onPressed: () => FavStore.toggle(meal),
          icon: Icon(fav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              color: fav ? p.accent : p.muted, size: 26),
        );
      },
    );
  }
}

/// Pulsing grey rows shown while meals load.
class SkeletonList extends StatefulWidget {
  const SkeletonList({super.key});
  @override
  State<SkeletonList> createState() => _SkeletonListState();
}

class _SkeletonListState extends State<SkeletonList>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 900))
    ..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        final color = Color.lerp(p.line, p.card, _c.value)!;
        return ListView.builder(
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
          itemCount: 5,
          itemBuilder: (_, __) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Container(
              height: 96,
              decoration: BoxDecoration(
                  color: color, borderRadius: BorderRadius.circular(20)),
            ),
          ),
        );
      },
    );
  }
}

/// Icon, one line of text and an optional hint, used when a list is empty.
class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String hint;
  const EmptyState(
      {super.key, required this.icon, required this.title, this.hint = ''});

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 48, color: p.accent),
          const SizedBox(height: 16),
          Text(title,
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 20, fontWeight: FontWeight.w700, color: p.text)),
          if (hint.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(hint,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 15, color: p.muted)),
          ],
        ]),
      ),
    );
  }
}

/// Large two-tone page title.
class ScreenTitle extends StatelessWidget {
  final String first;
  final String second;
  final String? kicker;
  const ScreenTitle(
      {super.key, required this.first, this.second = '', this.kicker});

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (kicker != null)
          Text(kicker!, style: TextStyle(fontSize: 15, color: p.muted)),
        Text.rich(TextSpan(children: [
          TextSpan(text: first, style: TextStyle(color: p.text)),
          if (second.isNotEmpty)
            TextSpan(text: '\n$second', style: TextStyle(color: p.muted)),
        ]),
            style: const TextStyle(
                fontSize: 32, fontWeight: FontWeight.w700, height: 1.15)),
      ],
    );
  }
}
