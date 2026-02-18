import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'package:elan/core/constants/app_constants.dart';
import 'package:elan/domain/entities/user.dart';
import 'package:elan/domain/repositories/user_repository.dart';
import 'package:elan/domain/usecases/streak/validate_streak.dart';

@GenerateNiceMocks([MockSpec<UserRepository>()])
import 'validate_streak_test.mocks.dart';

void main() {
  late ValidateStreak validateStreak;
  late MockUserRepository mockUserRepository;

  setUp(() {
    mockUserRepository = MockUserRepository();
    validateStreak = ValidateStreak(mockUserRepository);
  });

  group('ValidateStreak', () {
    test('increments streak when all answers correct and consecutive', () async {
      final yesterday = DateTime.now().subtract(const Duration(days: 1));
      final user = AppUser(
        uid: 'test-user',
        isPremium: true,
        streak: 5,
        lastReadingDate: yesterday,
      );

      when(mockUserRepository.updateUserFields(any, any))
          .thenAnswer((_) async {});

      final result = await validateStreak(
        user: user,
        questionsCorrect: 3,
      );

      expect(result.streak, 6);
    });

    test('resets streak when answers are wrong', () async {
      final user = AppUser(
        uid: 'test-user',
        streak: 5,
        lastReadingDate: DateTime.now().subtract(const Duration(days: 1)),
      );

      when(mockUserRepository.updateUserFields(any, any))
          .thenAnswer((_) async {});

      final result = await validateStreak(
        user: user,
        questionsCorrect: 2,
      );

      expect(result.streak, 0);
    });

    test('starts streak at 1 for first-time user', () async {
      final user = AppUser(
        uid: 'test-user',
        streak: 0,
        lastReadingDate: null,
      );

      when(mockUserRepository.updateUserFields(any, any))
          .thenAnswer((_) async {});

      final result = await validateStreak(
        user: user,
        questionsCorrect: 3,
      );

      expect(result.streak, 1);
    });

    test('caps streak at freeMaxStreak for free users', () async {
      final yesterday = DateTime.now().subtract(const Duration(days: 1));
      final user = AppUser(
        uid: 'test-user',
        isPremium: false,
        streak: AppConstants.freeMaxStreak - 1,
        lastReadingDate: yesterday,
      );

      when(mockUserRepository.updateUserFields(any, any))
          .thenAnswer((_) async {});

      final result = await validateStreak(
        user: user,
        questionsCorrect: 3,
      );

      expect(result.streak, AppConstants.freeMaxStreak);
    });

    test('does not cap streak for premium users', () async {
      final yesterday = DateTime.now().subtract(const Duration(days: 1));
      final user = AppUser(
        uid: 'test-user',
        isPremium: true,
        streak: 50,
        lastReadingDate: yesterday,
      );

      when(mockUserRepository.updateUserFields(any, any))
          .thenAnswer((_) async {});

      final result = await validateStreak(
        user: user,
        questionsCorrect: 3,
      );

      expect(result.streak, 51);
    });

    test('resets streak to 1 when not consecutive', () async {
      final twoDaysAgo = DateTime.now().subtract(const Duration(days: 3));
      final user = AppUser(
        uid: 'test-user',
        streak: 10,
        lastReadingDate: twoDaysAgo,
      );

      when(mockUserRepository.updateUserFields(any, any))
          .thenAnswer((_) async {});

      final result = await validateStreak(
        user: user,
        questionsCorrect: 3,
      );

      expect(result.streak, 1);
    });

    test('awards badge at level 10', () async {
      final yesterday = DateTime.now().subtract(const Duration(days: 1));
      final user = AppUser(
        uid: 'test-user',
        isPremium: true,
        streak: 9,
        badgeLevel: 0,
        lastReadingDate: yesterday,
      );

      when(mockUserRepository.updateUserFields(any, any))
          .thenAnswer((_) async {});

      final result = await validateStreak(
        user: user,
        questionsCorrect: 3,
      );

      expect(result.streak, 10);
      expect(result.badgeLevel, 10);
    });
  });
}
