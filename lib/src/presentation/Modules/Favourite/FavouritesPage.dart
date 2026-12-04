import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:foodfinder/src/config/utils/managers/app_constants.dart';
import 'package:foodfinder/src/data/local/localData_cubit/local_data_cubit.dart';
import 'package:foodfinder/src/presentation/Shared/Components.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../../../domain/models/FoodModel.dart';
import '../../Ads/ad_helper.dart';
import '../Home/Builders/FoodICard.dart';

class FavouritesPage extends StatefulWidget {
  /// Banner ads only run on Android and iOS; pass false to turn them off.
  final bool showAds;

  FavouritesPage({super.key, bool? showAds})
      : showAds = showAds ?? AdHelper.supported;

  @override
  State<FavouritesPage> createState() => _FavouritesPageState();
}

class _FavouritesPageState extends State<FavouritesPage> {
  List<Meal> meals = [];
  bool isLoaded = false;
  BannerAd? _bannerAd;

  @override
  void initState() {
    super.initState();
    getLocalData();
    if (widget.showAds) getAd();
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

  Future<void> getLocalData() async {
    final cubit = LocalDataCubit.get(context);
    final items = await cubit.getSharedDataList(AppConstants.favListNum);
    final loaded = <Meal>[];
    for (final element in items) {
      try {
        loaded.add(Meal.fromJson(await cubit.getSharedMap(element.toString())));
      } catch (_) {
        // Skip entries that can no longer be read.
      }
    }
    if (!mounted) return;
    setState(() {
      meals = loaded;
      isLoaded = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Favorites',
                    style: text.headlineMedium
                        ?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 2),
                Text('Swipe left to remove a dish',
                    style: text.bodyMedium
                        ?.copyWith(color: scheme.onSurfaceVariant)),
              ],
            ),
          ),
          Expanded(child: _body(scheme, text)),
          if (_bannerAd != null && widget.showAds) adWidget(),
        ],
      ),
    );
  }

  Widget _body(ColorScheme scheme, TextTheme text) {
    if (!isLoaded) {
      return const Center(child: CircularProgressIndicator());
    }
    if (meals.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.favorite_border_rounded,
                  size: 56, color: scheme.onSurfaceVariant),
              const SizedBox(height: 16),
              Text('No favorites yet',
                  style: text.titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              Text('Tap the heart on a dish to save it here.',
                  textAlign: TextAlign.center,
                  style: text.bodyMedium
                      ?.copyWith(color: scheme.onSurfaceVariant)),
            ],
          ),
        ),
      );
    }
    return ListView.separated(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      itemCount: meals.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) => _dismissible(index, scheme),
    );
  }

  Widget _dismissible(int index, ColorScheme scheme) {
    final meal = meals[index];
    return Dismissible(
      key: ValueKey(meal.strMeal ?? '$index'),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: scheme.error,
        ),
        child: Icon(Icons.delete_outline_rounded, color: scheme.onError),
      ),
      onDismissed: (direction) {
        LocalDataCubit.get(context)
            .deleteSharedItem(AppConstants.favListNum, meal.strMeal ?? '');
        setState(() => meals.remove(meal));
        showToast('Removed from favourites', context);
      },
      child: FoodItemBuilder(foodModel: meal, index: index),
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
