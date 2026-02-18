class AppConstants {
  AppConstants._();

  // Reading
  static const int freeReadingDurationMinutes = 10;
  static const int defaultPremiumReadingDurationMinutes = 15;
  static const List<int> premiumReadingDurationOptions = [10, 15, 20, 30];

  // Notifications
  static const int notificationWindowMinutes = 30;

  // Questions
  static const int questionsPerSession = 3;
  static const int optionsPerQuestion = 4;
  static const int requiredCorrectAnswers = 3;

  // Streak
  static const int freeMaxStreak = 3;
  static const List<int> badgeLevels = [10, 50, 100];

  // Badge names
  static const Map<int, String> badgeNames = {
    0: 'Débutant',
    10: 'Lecteur Assidu',
    50: 'Bibliophile',
    100: 'Maître Lecteur',
  };

  // RevenueCat
  static const String revenueCatApiKeyIos = 'YOUR_REVENUECAT_IOS_KEY';
  static const String revenueCatApiKeyAndroid = 'YOUR_REVENUECAT_ANDROID_KEY';
  static const String premiumEntitlementId = 'premium';
}
