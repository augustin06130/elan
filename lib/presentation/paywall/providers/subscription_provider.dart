import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

import '../../../core/constants/app_constants.dart';
import '../../../data/providers.dart';

class SubscriptionState {
  final bool isPremium;
  final bool isLoading;
  final String? error;
  final Package? monthlyPackage;
  final Package? annualPackage;

  const SubscriptionState({
    this.isPremium = false,
    this.isLoading = false,
    this.error,
    this.monthlyPackage,
    this.annualPackage,
  });

  SubscriptionState copyWith({
    bool? isPremium,
    bool? isLoading,
    String? error,
    Package? monthlyPackage,
    Package? annualPackage,
  }) {
    return SubscriptionState(
      isPremium: isPremium ?? this.isPremium,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      monthlyPackage: monthlyPackage ?? this.monthlyPackage,
      annualPackage: annualPackage ?? this.annualPackage,
    );
  }
}

class SubscriptionNotifier extends StateNotifier<SubscriptionState> {
  final Ref _ref;

  SubscriptionNotifier(this._ref) : super(const SubscriptionState()) {
    _init();
  }

  void _init() {
    // Check current entitlements on init
    Purchases.getCustomerInfo().then((customerInfo) {
      _syncPremiumStatus(customerInfo);
    });

    // Listen for future changes (renewals, cancellations, etc.)
    Purchases.addCustomerInfoUpdateListener(_syncPremiumStatus);

    // Load offerings
    loadOfferings();
  }

  void _syncPremiumStatus(CustomerInfo customerInfo) {
    final isPremium = customerInfo
            .entitlements.all[AppConstants.premiumEntitlementId]?.isActive ==
        true;
    state = state.copyWith(isPremium: isPremium);

    // Sync to Firestore
    final user = _ref.read(currentUserProvider).valueOrNull;
    if (user != null) {
      _ref
          .read(userRepositoryProvider)
          .updateUserFields(user.uid, {'isPremium': isPremium});
    }
  }

  Future<void> loadOfferings() async {
    try {
      final offerings = await Purchases.getOfferings();
      state = state.copyWith(
        monthlyPackage: offerings.current?.monthly,
        annualPackage: offerings.current?.annual,
      );
    } catch (e) {
      // Offerings failed to load — prices will fall back to hardcoded values
    }
  }

  Future<void> purchaseMonthly() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final package = state.monthlyPackage;
      if (package == null) {
        // Try to reload offerings
        final offerings = await Purchases.getOfferings();
        final monthly = offerings.current?.monthly;
        if (monthly == null) {
          state = state.copyWith(
            isLoading: false,
            error: 'Offre mensuelle indisponible.',
          );
          return;
        }
        await Purchases.purchasePackage(monthly);
      } else {
        await Purchases.purchasePackage(package);
      }
      state = state.copyWith(isLoading: false);
    } on PurchasesErrorCode catch (e) {
      if (e == PurchasesErrorCode.purchaseCancelledError) {
        state = state.copyWith(isLoading: false);
        return;
      }
      state = state.copyWith(
        isLoading: false,
        error: 'Erreur lors de l\'achat. Veuillez réessayer.',
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Erreur lors de l\'achat. Veuillez réessayer.',
      );
    }
  }

  Future<void> purchaseAnnual() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final package = state.annualPackage;
      if (package == null) {
        final offerings = await Purchases.getOfferings();
        final annual = offerings.current?.annual;
        if (annual == null) {
          state = state.copyWith(
            isLoading: false,
            error: 'Offre annuelle indisponible.',
          );
          return;
        }
        await Purchases.purchasePackage(annual);
      } else {
        await Purchases.purchasePackage(package);
      }
      state = state.copyWith(isLoading: false);
    } on PurchasesErrorCode catch (e) {
      if (e == PurchasesErrorCode.purchaseCancelledError) {
        state = state.copyWith(isLoading: false);
        return;
      }
      state = state.copyWith(
        isLoading: false,
        error: 'Erreur lors de l\'achat. Veuillez réessayer.',
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Erreur lors de l\'achat. Veuillez réessayer.',
      );
    }
  }

  Future<void> restorePurchases() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final customerInfo = await Purchases.restorePurchases();
      _syncPremiumStatus(customerInfo);
      state = state.copyWith(isLoading: false);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Erreur lors de la restauration.',
      );
    }
  }

  @override
  void dispose() {
    Purchases.removeCustomerInfoUpdateListener(_syncPremiumStatus);
    super.dispose();
  }
}

final subscriptionProvider =
    StateNotifierProvider<SubscriptionNotifier, SubscriptionState>((ref) {
  return SubscriptionNotifier(ref);
});
