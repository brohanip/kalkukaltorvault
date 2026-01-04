import 'package:flutter/foundation.dart';
import 'dart:io';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'premium_service.dart';

class AdmobService {
  InterstitialAd? _interstitialAd;
  PremiumService? _premiumService;
  
  void setPremiumService(PremiumService premiumService) {
    _premiumService = premiumService;
  }

  static String get interstitialAdUnitId {
    if (Platform.isAndroid) {
      return 'ca-app-pub-6080142828978604/7632716421'; // Real Ad Unit ID
    } else if (Platform.isIOS) {
      // TODO: Add your real iOS Ad Unit ID if you have one
      return 'ca-app-pub-3940256099942544/4411468910'; // iOS Test ID
    } else {
      throw UnsupportedError('Unsupported platform');
    }
  }

  void createInterstitialAd() {
    InterstitialAd.load(
      adUnitId: interstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitialAd = ad;
        },
        onAdFailedToLoad: (error) {
          _interstitialAd = null;
        },
      ),
    );
  }

  void loadInterstitialAd() {
    createInterstitialAd();
  }

  void showInterstitialAd({VoidCallback? onAdDismissed}) {
    // Check jika user premium, skip ads
    if (_premiumService?.isPremium ?? false) {
      debugPrint('User premium, skipping ads');
      onAdDismissed?.call();
      return;
    }
    
    if (_interstitialAd == null) {
      onAdDismissed?.call();
      loadInterstitialAd();
      return;
    }
    _interstitialAd!.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        onAdDismissed?.call();
        loadInterstitialAd();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        onAdDismissed?.call();
        loadInterstitialAd();
      },
    );
    _interstitialAd!.show();
    _interstitialAd = null;
  }
}
