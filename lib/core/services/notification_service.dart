import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';

/// Requests notification permissions. Returns true if granted.
Future<bool> requestNotificationPermission() async {
  final messaging = FirebaseMessaging.instance;
  final settings = await messaging.requestPermission(
    alert: true,
    badge: true,
    sound: true,
  );
  return settings.authorizationStatus == AuthorizationStatus.authorized ||
      settings.authorizationStatus == AuthorizationStatus.provisional;
}

/// Provider that manages FCM token lifecycle.
/// Watches auth state — when user is logged in, gets and stores the FCM token.
final fcmTokenProvider = Provider<void>((ref) {
  final user = ref.watch(authStateProvider).valueOrNull;
  if (user == null) return;

  final messaging = FirebaseMessaging.instance;

  // iOS: show notifications when app is in foreground
  messaging.setForegroundNotificationPresentationOptions(
    alert: true,
    badge: true,
    sound: true,
  );

  // Get and store current token
  messaging.getToken().then((token) {
    if (token != null) {
      ref.read(userRepositoryProvider).updateUserFields(user.uid, {
        'fcmToken': token,
      });
    }
  });

  // Listen for token refresh
  final sub = messaging.onTokenRefresh.listen((token) {
    ref.read(userRepositoryProvider).updateUserFields(user.uid, {
      'fcmToken': token,
    });
  });

  ref.onDispose(() => sub.cancel());
});
