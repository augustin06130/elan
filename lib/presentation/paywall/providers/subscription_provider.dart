import 'package:flutter_riverpod/flutter_riverpod.dart';

class SubscriptionState {
  final bool isPremium;
  final bool isLoading;
  final String? error;

  const SubscriptionState({
    this.isPremium = false,
    this.isLoading = false,
    this.error,
  });

  SubscriptionState copyWith({
    bool? isPremium,
    bool? isLoading,
    String? error,
  }) {
    return SubscriptionState(
      isPremium: isPremium ?? this.isPremium,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class SubscriptionNotifier extends StateNotifier<SubscriptionState> {
  SubscriptionNotifier() : super(const SubscriptionState());

  Future<void> purchaseMonthly() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      // TODO: Integrate RevenueCat purchases_flutter
      // final offerings = await Purchases.getOfferings();
      // await Purchases.purchasePackage(offerings.current!.monthly!);
      state = state.copyWith(isPremium: true, isLoading: false);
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
      // TODO: Integrate RevenueCat purchases_flutter
      state = state.copyWith(isPremium: true, isLoading: false);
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
      // TODO: Integrate RevenueCat
      // final customerInfo = await Purchases.restorePurchases();
      // final isPremium = customerInfo.entitlements.all['premium']?.isActive ?? false;
      state = state.copyWith(isLoading: false);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Erreur lors de la restauration.',
      );
    }
  }
}

final subscriptionProvider =
    StateNotifierProvider<SubscriptionNotifier, SubscriptionState>((ref) {
  return SubscriptionNotifier();
});
