import 'package:flutter/material.dart';
import 'package:foodfinder/src/domain/models/FoodModel.dart';

import '../detailsPage.dart';

class FoodItemBuilder extends StatelessWidget {
  final Meal foodModel;
  final int index;

  const FoodItemBuilder(
      {super.key, required this.foodModel, required this.index});

  void _open(BuildContext context) {
    Navigator.of(context).push(MaterialPageRoute(
        builder: (context) => DetailsPage(
              foodModel,
              index: index,
            )));
  }

  // Neutral tile while the photo loads; the photo fades in over it.
  static Widget _photoFrame(
      ColorScheme scheme, Widget child, int? frame, bool sync) {
    if (sync) return child;
    return Stack(fit: StackFit.expand, children: [
      ColoredBox(color: scheme.surfaceContainerHighest),
      AnimatedOpacity(
        opacity: frame == null ? 0 : 1,
        duration: const Duration(milliseconds: 250),
        child: child,
      ),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final category = foodModel.strCategory;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _open(context),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: <Widget>[
              Hero(
                tag: index,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: SizedBox(
                    height: 72,
                    width: 72,
                    child: Image.network(
                      foodModel.strMealThumb ?? '',
                      fit: BoxFit.cover,
                      cacheWidth: 216,
                      frameBuilder: (_, child, frame, sync) =>
                          _photoFrame(scheme, child, frame, sync),
                      errorBuilder: (_, __, ___) => ColoredBox(
                        color: scheme.surfaceContainerHighest,
                        child: Icon(Icons.restaurant_rounded,
                            color: scheme.onSurfaceVariant),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      foodModel.strMeal ?? 'Food Name',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: text.titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    if (category != null && category.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 3),
                        decoration: BoxDecoration(
                          color: scheme.primary.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(100),
                        ),
                        child: Text(
                          category,
                          style: text.labelMedium?.copyWith(
                              color: scheme.primary,
                              fontWeight: FontWeight.w500),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: scheme.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}
