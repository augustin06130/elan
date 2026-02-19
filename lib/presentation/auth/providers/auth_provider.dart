import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

import '../../../data/providers.dart';

final authNotifierProvider =
    StateNotifierProvider<AuthNotifier, AsyncValue<void>>((ref) {
  return AuthNotifier(ref);
});

class AuthNotifier extends StateNotifier<AsyncValue<void>> {
  final Ref _ref;

  AuthNotifier(this._ref) : super(const AsyncData(null));

  Future<void> signInAnonymously() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => _ref.read(signInAnonymouslyProvider).call(),
    );
    if (state is AsyncData) await _logInToRevenueCat();
  }

  Future<void> signInWithGoogle() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => _ref.read(signInWithGoogleProvider).call(),
    );
    if (state is AsyncData) await _logInToRevenueCat();
  }

  Future<void> signInWithApple() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => _ref.read(signInWithAppleProvider).call(),
    );
    if (state is AsyncData) await _logInToRevenueCat();
  }

  Future<void> signOut() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => _ref.read(authRepositoryProvider).signOut(),
    );
    try {
      await Purchases.logOut();
    } catch (_) {
      // RevenueCat logout is best-effort
    }
  }

  Future<void> _logInToRevenueCat() async {
    try {
      final uid = _ref.read(authRepositoryProvider).currentUser?.uid;
      if (uid != null) {
        await Purchases.logIn(uid);
      }
    } catch (_) {
      // RevenueCat login is best-effort — don't block auth flow
    }
  }
}
