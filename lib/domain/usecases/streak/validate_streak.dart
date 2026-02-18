import '../../../core/constants/app_constants.dart';
import '../../../core/utils/date_utils.dart';
import '../../entities/user.dart';
import '../../repositories/user_repository.dart';

class ValidateStreak {
  final UserRepository _userRepository;

  ValidateStreak(this._userRepository);

  Future<AppUser> call({
    required AppUser user,
    required int questionsCorrect,
  }) async {
    final allCorrect = questionsCorrect >= AppConstants.requiredCorrectAnswers;

    if (!allCorrect) {
      // Failed: reset streak to 0
      final updatedUser = user.copyWith(streak: 0);
      await _userRepository.updateUserFields(user.uid, {
        'streak': 0,
      });
      return updatedUser;
    }

    // Check consecutivity: lastReadingDate should be yesterday or null (first day)
    final isConsecutive = user.lastReadingDate == null ||
        AppDateUtils.isYesterday(user.lastReadingDate!);

    int newStreak;
    if (isConsecutive) {
      newStreak = user.streak + 1;
    } else {
      // Not consecutive: reset to 1
      newStreak = 1;
    }

    // Free users: cap streak at freeMaxStreak
    if (!user.isPremium && newStreak > AppConstants.freeMaxStreak) {
      newStreak = AppConstants.freeMaxStreak;
    }

    // Check badge levels
    int newBadgeLevel = user.badgeLevel;
    for (final level in AppConstants.badgeLevels) {
      if (newStreak >= level && level > newBadgeLevel) {
        newBadgeLevel = level;
      }
    }

    final updatedUser = user.copyWith(
      streak: newStreak,
      lastReadingDate: DateTime.now(),
      badgeLevel: newBadgeLevel,
    );

    await _userRepository.updateUserFields(user.uid, {
      'streak': newStreak,
      'lastReadingDate': DateTime.now(),
      'badgeLevel': newBadgeLevel,
    });

    return updatedUser;
  }
}
