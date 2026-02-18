import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../providers/reading_session_provider.dart';
import '../widgets/reading_timer.dart';
import '../widgets/text_display.dart';

class ReadingScreen extends ConsumerStatefulWidget {
  final String segmentId;
  final String sessionId;

  const ReadingScreen({
    super.key,
    required this.segmentId,
    required this.sessionId,
  });

  @override
  ConsumerState<ReadingScreen> createState() => _ReadingScreenState();
}

class _ReadingScreenState extends ConsumerState<ReadingScreen>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    Future.microtask(() {
      ref
          .read(readingSessionProvider.notifier)
          .startSession(widget.segmentId, widget.sessionId);
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      // Pause timer when app goes to background
      ref.read(readingSessionProvider.notifier).pauseTimer();
    } else if (state == AppLifecycleState.resumed) {
      ref.read(readingSessionProvider.notifier).resumeTimer();
    }
  }

  @override
  Widget build(BuildContext context) {
    final sessionState = ref.watch(readingSessionProvider);

    ref.listen<ReadingSessionState>(readingSessionProvider, (prev, next) {
      if (next.isCompleted && !(prev?.isCompleted ?? false)) {
        context.pushReplacement('/questions', extra: {
          'segmentId': widget.segmentId,
          'sessionId': widget.sessionId,
        });
      }
    });

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          _showExitDialog(context);
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Column(
            children: [
              // Timer bar
              ReadingTimer(
                remainingSeconds: sessionState.remainingSeconds,
                totalSeconds: sessionState.totalSeconds,
              ),
              // Text content
              Expanded(
                child: TextDisplay(
                  text: sessionState.segmentText,
                  isLoading: sessionState.isLoading,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showExitDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Quitter la lecture ?'),
        content: const Text(
          'Si vous quittez maintenant, votre session sera considérée comme échouée.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Continuer'),
          ),
          TextButton(
            onPressed: () {
              ref.read(readingSessionProvider.notifier).failSession();
              Navigator.pop(context);
              context.go('/');
            },
            child: Text(
              'Quitter',
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
  }
}
