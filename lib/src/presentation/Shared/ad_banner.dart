import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../Ads/ad_helper.dart';

/// The existing AdMob banner, unchanged ad unit, shown only on a phone.
class AdBanner extends StatefulWidget {
  /// Tests switch this off so no plugin call is made.
  static bool enabled = true;
  const AdBanner({super.key});
  @override
  State<AdBanner> createState() => _AdBannerState();
}

class _AdBannerState extends State<AdBanner> {
  BannerAd? _ad;
  bool _requested = false;

  /// Loads an anchored adaptive banner no wider than the space it is given,
  /// so it is never clipped on a narrow screen.
  Future<void> _load(double width) async {
    final size = await AdSize.getCurrentOrientationAnchoredAdaptiveBannerAdSize(
        width.truncate());
    if (!mounted) return;
    BannerAd(
      adUnitId: AdHelper.bannerAdUnitId,
      request: const AdRequest(),
      size: size ?? AdSize.banner,
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          if (mounted) {
            setState(() => _ad = ad as BannerAd);
          } else {
            ad.dispose();
          }
        },
        onAdFailedToLoad: (ad, err) => ad.dispose(),
      ),
    ).load();
  }

  @override
  void dispose() {
    _ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      if (!_requested && !kIsWeb && AdBanner.enabled && c.maxWidth.isFinite) {
        _requested = true;
        WidgetsBinding.instance.addPostFrameCallback((_) => _load(c.maxWidth));
      }
      final ad = _ad;
      if (ad == null) return const SizedBox.shrink();
      return Align(
        alignment: Alignment.topCenter,
        child: SizedBox(
          width: ad.size.width.toDouble(),
          height: ad.size.height.toDouble(),
          child: AdWidget(ad: ad),
        ),
      );
    });
  }
}
