import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/date_utils.dart';

class ReadingTimer extends StatelessWidget {
  final int remainingSeconds;
  final int totalSeconds;

  const ReadingTimer({
    super.key,
    required this.remainingSeconds,
    required this.totalSeconds,
  });

  @override
  Widget build(BuildContext context) {
    final progress = totalSeconds > 0
        ? (totalSeconds - remainingSeconds) / totalSeconds
        : 0.0;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.timer_outlined,
                size: 20,
                color: _timerColor,
              ),
              const SizedBox(width: 8),
              Text(
                AppDateUtils.formatDuration(
                  Duration(seconds: remainingSeconds),
                ),
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: _timerColor,
                      fontFeatures: [const FontFeature.tabularFigures()],
                    ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: AppColors.cardBorder,
              valueColor: AlwaysStoppedAnimation<Color>(_timerColor),
              minHeight: 4,
            ),
          ),
        ],
      ),
    );
  }

  Color get _timerColor {
    if (remainingSeconds <= 60) return AppColors.error;
    if (remainingSeconds <= 120) return AppColors.warning;
    return AppColors.primary;
  }
}
