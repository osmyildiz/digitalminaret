import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

import '../../core/constants/app_constants.dart';

class PremiumOffer {
  const PremiumOffer({
    required this.priceLabel,
    this.storePackage,
    this.storeProduct,
  });

  final String priceLabel;
  final Package? storePackage;
  final StoreProduct? storeProduct;
}

class PremiumService {
  PremiumService._internal();
  static final PremiumService _instance = PremiumService._internal();
  factory PremiumService() => _instance;

  bool _initialized = false;

  Future<bool> initialize() async {
    if (_initialized) {
      return true;
    }
    if (kIsWeb) {
      return false;
    }

    final apiKey = _platformApiKey();
    if (apiKey.isEmpty) {
      return false;
    }

    try {
      final config = PurchasesConfiguration(apiKey);
      await Purchases.configure(config);
      _initialized = true;
      return true;
    } catch (error) {
      // If already configured elsewhere (e.g. app bootstrap), continue.
      final message = error.toString().toLowerCase();
      if (message.contains('already') && message.contains('configure')) {
        _initialized = true;
        return true;
      }
      debugPrint('[Premium] initialize failed: $error');
      return false;
    }
  }

  /// Dev-only override: `--dart-define=FORCE_PREMIUM=true` renders the app
  /// as if the premium entitlement were active (badge previews, screenshots).
  static const bool _debugForcePremium = bool.fromEnvironment('FORCE_PREMIUM');

  Future<bool> isPremium() async {
    if (_debugForcePremium) {
      return true;
    }
    final ok = await initialize();
    if (!ok) {
      return false;
    }
    try {
      final info = await Purchases.getCustomerInfo();
      return info.entitlements.active.containsKey(
        AppConstants.premiumEntitlementId,
      );
    } catch (error) {
      debugPrint('[Premium] getCustomerInfo failed: $error');
      return false;
    }
  }

  Future<PremiumOffer?> loadOffer() async {
    final ok = await initialize();
    if (!ok) {
      return null;
    }

    try {
      final offerings = await Purchases.getOfferings();
      final candidates = <Package>[
        ...(offerings.current?.availablePackages ?? const <Package>[]),
        for (final offering in offerings.all.values)
          ...offering.availablePackages,
      ];
      for (final package in candidates) {
        // On the App Store the store identifier is exactly `premium_yearly`.
        // Google Play reports subscriptions as `<subId>:<basePlanId>`, e.g.
        // `premium_yearly:annual`, so also accept that prefixed form —
        // otherwise Android would skip the offering package and fall back to
        // getProducts(), losing offering-based purchase attribution.
        final id = package.storeProduct.identifier;
        if (id == AppConstants.premiumYearlyProductId ||
            id.startsWith('${AppConstants.premiumYearlyProductId}:')) {
          return PremiumOffer(
            priceLabel: package.storeProduct.priceString,
            storePackage: package,
          );
        }
      }
    } catch (error) {
      debugPrint('[Premium] getOfferings failed: $error');
    }

    // Fallback: fetch the product directly.
    try {
      final products = await Purchases.getProducts(const [
        AppConstants.premiumYearlyProductId,
      ]);
      if (products.isNotEmpty) {
        return PremiumOffer(
          priceLabel: products.first.priceString,
          storeProduct: products.first,
        );
      }
    } catch (error) {
      debugPrint('[Premium] getProducts failed: $error');
    }
    return null;
  }

  Future<bool> purchase(PremiumOffer offer) async {
    final ok = await initialize();
    if (!ok) {
      return false;
    }
    try {
      final PurchaseParams params;
      if (offer.storePackage != null) {
        params = PurchaseParams.package(offer.storePackage!);
      } else if (offer.storeProduct != null) {
        params = PurchaseParams.storeProduct(offer.storeProduct!);
      } else {
        return false;
      }
      final result = await Purchases.purchase(params);
      return result.customerInfo.entitlements.active.containsKey(
        AppConstants.premiumEntitlementId,
      );
    } catch (_) {
      return false;
    }
  }

  Future<bool> restore() async {
    final ok = await initialize();
    if (!ok) {
      return false;
    }
    try {
      final info = await Purchases.restorePurchases();
      return info.entitlements.active.containsKey(
        AppConstants.premiumEntitlementId,
      );
    } catch (error) {
      debugPrint('[Premium] restore failed: $error');
      return false;
    }
  }

  String manageSubscriptionsUrl() {
    if (!kIsWeb && Platform.isAndroid) {
      return AppConstants.androidManageSubscriptionsUrl;
    }
    return AppConstants.iosManageSubscriptionsUrl;
  }

  String _platformApiKey() {
    if (kIsWeb) {
      return '';
    }
    if (Platform.isIOS) {
      return AppConstants.revenueCatAppleApiKey;
    }
    if (Platform.isAndroid) {
      return AppConstants.revenueCatGoogleApiKey;
    }
    return '';
  }
}
