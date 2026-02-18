import '../../../core/constants/app_constants.dart';
import '../../entities/user.dart';

class StreakInfo {
  final int currentStreak;
  final int badgeLevel;
  final String badgeName;
  final int? nextBadgeAt;
  final bool isMaxedForFree;

  const StreakInfo({
    required this.currentStreak,
    required this.badgeLevel,
    required this.badgeName,
    this.nextBadgeAt,
    this.isMaxedForFree = false,
  });
}

class GetStreakInfo {
  StreakInfo call(AppUser user) {
    int? nextBadge;
    for (final level in AppConstants.badgeLevels) {
      if (level > user.streak) {
        nextBadge = level;
        break;
      }
    }

    return StreakInfo(
      currentStreak: user.streak,
      badgeLevel: user.badgeLevel,
      badgeName: AppConstants.badgeNames[user.badgeLevel] ?? 'Débutant',
      nextBadgeAt: nextBadge,
      isMaxedForFree:
          !user.isPremium && user.streak >= AppConstants.freeMaxStreak,
    );
  }
}
