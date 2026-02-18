import 'package:flutter_test/flutter_test.dart';

import 'package:elan/core/constants/app_constants.dart';
import 'package:elan/core/utils/date_utils.dart';

void main() {
  group('AppConstants', () {
    test('free reading duration is 10 minutes', () {
      expect(AppConstants.freeReadingDurationMinutes, 10);
    });

    test('questions per session is 3', () {
      expect(AppConstants.questionsPerSession, 3);
    });

    test('free max streak is 3', () {
      expect(AppConstants.freeMaxStreak, 3);
    });

    test('badge levels are 10, 50, 100', () {
      expect(AppConstants.badgeLevels, [10, 50, 100]);
    });
  });

  group('AppDateUtils', () {
    test('isToday returns true for today', () {
      expect(AppDateUtils.isToday(DateTime.now()), true);
    });

    test('isToday returns false for yesterday', () {
      final yesterday = DateTime.now().subtract(const Duration(days: 1));
      expect(AppDateUtils.isToday(yesterday), false);
    });

    test('isYesterday returns true for yesterday', () {
      final yesterday = DateTime.now().subtract(const Duration(days: 1));
      expect(AppDateUtils.isYesterday(yesterday), true);
    });

    test('isYesterday returns false for today', () {
      expect(AppDateUtils.isYesterday(DateTime.now()), false);
    });

    test('formatDuration formats correctly', () {
      expect(
        AppDateUtils.formatDuration(const Duration(minutes: 5, seconds: 30)),
        '05:30',
      );
      expect(
        AppDateUtils.formatDuration(const Duration(minutes: 10, seconds: 0)),
        '10:00',
      );
    });
  });
}
