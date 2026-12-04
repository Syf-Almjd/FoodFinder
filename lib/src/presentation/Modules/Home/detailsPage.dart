import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:foodfinder/src/config/utils/managers/app_constants.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../../../data/local/localData_cubit/local_data_cubit.dart';
import '../../../domain/models/FoodModel.dart';
import '../../Ads/ad_helper.dart';
import '../../Shared/Components.dart';

class DetailsPage extends StatefulWidget {
  final Meal meal;

  final int index;

  /// Banner ads only run on Android and iOS; pass false to turn them off.
  final bool showAds;

  DetailsPage(this.meal,
      {super.key, required this.index, bool? showAds})
      : showAds = showAds ?? AdHelper.supported;

  @override
  State<DetailsPage> createState() => _DetailsPageState();
}

class _DetailsPageState extends State<DetailsPage> {
  BannerAd? _bannerAd;
  bool _isFavourite = false;

  @override
  void initState() {
    super.initState();
    if (widget.showAds) getAd();
    _loadFavourite();
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    super.dispose();
  }

  void getAd() {
    BannerAd(
      adUnitId: AdHelper.bannerAdUnitId,
      request: const AdRequest(),
      size: AdSize.banner,
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          if (!mounted) return;
          setState(() {
            _bannerAd = ad as BannerAd;
          });
        },
        onAdFailedToLoad: (ad, err) {
          ad.dispose();
        },
      ),
    ).load();
  }

  Future<void> _loadFavourite() async {
    final saved = await LocalDataCubit.get(context)
        .getSharedDataList(AppConstants.favListNum);
    if (!mounted) return;
    setState(() => _isFavourite = saved.contains(widget.meal.strMeal));
  }

  Future<void> _toggleFavourite() async {
    final cubit = LocalDataCubit.get(context);
    final name = widget.meal.strMeal ?? '';
    final nowFavourite = !_isFavourite;
    setState(() => _isFavourite = nowFavourite);
    if (nowFavourite) {
      await cubit.saveSharedMap(AppConstants.favListNum, widget.meal.toJson());
    } else {
      await cubit.deleteSharedItem(AppConstants.favListNum, name);
    }
    if (!mounted) return;
    showToast(nowFavourite ? 'Saved to favourites' : 'Removed from favourites',
        context);
  }

  List<MapEntry<String, String>> get _ingredients {
    final m = widget.meal;
    final names = [
      m.strIngredient1,
      m.strIngredient2,
      m.strIngredient3,
      m.strIngredient4,
      m.strIngredient5,
      m.strIngredient6,
    ];
    final measures = [
      m.strMeasure1,
      m.strMeasure2,
      m.strMeasure3,
      m.strMeasure4,
      m.strMeasure5,
      m.strMeasure6,
    ];
    return [
      for (var i = 0; i < names.length; i++)
        if ((names[i] ?? '').trim().isNotEmpty)
          MapEntry(names[i]!.trim(), (measures[i] ?? '').trim()),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final meal = widget.meal;
    final youtube = meal.strYoutube ?? '';
    final instructions = (meal.strInstructions ?? '').trim();
    final ingredients = _ingredients;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 300,
            backgroundColor: scheme.surface,
            surfaceTintColor: Colors.transparent,
            leading: Padding(
              padding: const EdgeInsets.all(6),
              child: IconButton.filledTonal(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.arrow_back_rounded),
              ),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.all(6),
                child: IconButton.filledTonal(
                  tooltip:
                      _isFavourite ? 'Remove from favourites' : 'Add to favourites',
                  onPressed: _toggleFavourite,
                  icon: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    transitionBuilder: (child, anim) =>
                        ScaleTransition(scale: anim, child: child),
                    child: Icon(
                      _isFavourite
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      key: ValueKey(_isFavourite),
                      color: _isFavourite ? scheme.primary : null,
                    ),
                  ),
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Hero(
                tag: widget.index,
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                      bottom: Radius.circular(28)),
                  child: Image.network(
                    meal.strMealThumb ?? '',
                    fit: BoxFit.cover,
                    frameBuilder: (_, child, frame, sync) => sync
                        ? child
                        : Stack(fit: StackFit.expand, children: [
                            ColoredBox(color: scheme.surfaceContainerHighest),
                            AnimatedOpacity(
                              opacity: frame == null ? 0 : 1,
                              duration: const Duration(milliseconds: 250),
                              child: child,
                            ),
                          ]),
                    errorBuilder: (_, __, ___) => ColoredBox(
                      color: scheme.surfaceContainerHighest,
                      child: Icon(Icons.restaurant_rounded,
                          size: 64, color: scheme.onSurfaceVariant),
                    ),
                  ),
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
            sliver: SliverList.list(children: [
              Text(meal.strMeal ?? 'Food',
                  style:
                      text.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if ((meal.strCategory ?? '').isNotEmpty)
                    _Pill(label: meal.strCategory!, accent: true),
                  if ((meal.strArea ?? '').isNotEmpty)
                    _Pill(label: meal.strArea!),
                ],
              ),
              if (youtube.isNotEmpty) ...[
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => openUrl(youtube),
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: const Text('Watch how to cook it'),
                  ),
                ),
              ],
              if (ingredients.isNotEmpty) ...[
                const SizedBox(height: 28),
                Text('Ingredients',
                    style: text.titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                Card(
                  child: Column(
                    children: [
                      for (var i = 0; i < ingredients.length; i++) ...[
                        if (i > 0)
                          Divider(
                              height: 1,
                              indent: 16,
                              endIndent: 16,
                              color: scheme.outlineVariant),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 12),
                          child: Row(
                            children: [
                              Expanded(child: Text(ingredients[i].key)),
                              Text(ingredients[i].value,
                                  style: TextStyle(
                                      color: scheme.onSurfaceVariant)),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
              if (instructions.isNotEmpty) ...[
                const SizedBox(height: 28),
                Text('Instructions',
                    style: text.titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                Text(instructions,
                    style: text.bodyMedium?.copyWith(height: 1.5)),
              ],
              if (_bannerAd != null && widget.showAds) ...[
                const SizedBox(height: 24),
                adWidget(),
              ],
            ]),
          ),
        ],
      ),
    );
  }

  Widget adWidget() {
    return Align(
      alignment: Alignment.topCenter,
      child: SizedBox(
        width: _bannerAd!.size.width.toDouble(),
        height: _bannerAd!.size.height.toDouble(),
        child: AdWidget(ad: _bannerAd!),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  final String label;
  final bool accent;

  const _Pill({required this.label, this.accent = false});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: accent
            ? scheme.primary.withValues(alpha: 0.14)
            : scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(100),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: accent ? scheme.primary : scheme.onSurfaceVariant,
              fontWeight: FontWeight.w500,
            ),
      ),
    );
  }
}
