import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/routing/app_router.dart';
import 'core/services/notification_service.dart';
import 'core/theme/app_theme.dart';

class ElanApp extends ConsumerStatefulWidget {
  const ElanApp({super.key});

  @override
  ConsumerState<ElanApp> createState() => _ElanAppState();
}

class _ElanAppState extends ConsumerState<ElanApp> {
  final _scaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();

  @override
  void initState() {
    super.initState();
    _setupNotificationHandlers();
  }

  void _setupNotificationHandlers() {
    // Handle notification taps when app is in background
    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      ref.read(routerProvider).go('/');
    });

    // Handle notification taps when app was terminated
    FirebaseMessaging.instance.getInitialMessage().then((message) {
      if (message != null) {
        Future.delayed(const Duration(milliseconds: 500), () {
          if (mounted) ref.read(routerProvider).go('/');
        });
      }
    });

    // Handle foreground messages (show a SnackBar)
    FirebaseMessaging.onMessage.listen((message) {
      final notification = message.notification;
      if (notification != null) {
        _scaffoldMessengerKey.currentState?.showSnackBar(
          SnackBar(
            content: Text(notification.body ?? 'Nouvelle notification'),
            action: SnackBarAction(
              label: 'Lire',
              onPressed: () => ref.read(routerProvider).go('/'),
            ),
            duration: const Duration(seconds: 5),
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // Eagerly initialize FCM token management
    ref.watch(fcmTokenProvider);

    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'Élan',
      theme: AppTheme.lightTheme,
      debugShowCheckedModeBanner: false,
      scaffoldMessengerKey: _scaffoldMessengerKey,
      routerConfig: router,
    );
  }
}
