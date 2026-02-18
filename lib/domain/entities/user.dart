class AppUser {
  final String uid;
  final bool isPremium;
  final int streak;
  final DateTime? lastReadingDate;
  final int badgeLevel;
  final int preferredTimeStart; // Hour (0-23)
  final int preferredTimeEnd;   // Hour (0-23)
  final int readingDuration;    // Minutes
  final String? currentBookId;
  final int currentSegmentIndex;
  final String? fcmToken;
  final bool onboardingCompleted;

  const AppUser({
    required this.uid,
    this.isPremium = false,
    this.streak = 0,
    this.lastReadingDate,
    this.badgeLevel = 0,
    this.preferredTimeStart = 8,
    this.preferredTimeEnd = 22,
    this.readingDuration = 10,
    this.currentBookId,
    this.currentSegmentIndex = 0,
    this.fcmToken,
    this.onboardingCompleted = false,
  });

  AppUser copyWith({
    String? uid,
    bool? isPremium,
    int? streak,
    DateTime? lastReadingDate,
    int? badgeLevel,
    int? preferredTimeStart,
    int? preferredTimeEnd,
    int? readingDuration,
    String? currentBookId,
    int? currentSegmentIndex,
    String? fcmToken,
    bool? onboardingCompleted,
  }) {
    return AppUser(
      uid: uid ?? this.uid,
      isPremium: isPremium ?? this.isPremium,
      streak: streak ?? this.streak,
      lastReadingDate: lastReadingDate ?? this.lastReadingDate,
      badgeLevel: badgeLevel ?? this.badgeLevel,
      preferredTimeStart: preferredTimeStart ?? this.preferredTimeStart,
      preferredTimeEnd: preferredTimeEnd ?? this.preferredTimeEnd,
      readingDuration: readingDuration ?? this.readingDuration,
      currentBookId: currentBookId ?? this.currentBookId,
      currentSegmentIndex: currentSegmentIndex ?? this.currentSegmentIndex,
      fcmToken: fcmToken ?? this.fcmToken,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
    );
  }
}
