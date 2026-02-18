import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'package:elan/domain/entities/reading_session.dart';
import 'package:elan/domain/entities/user.dart';
import 'package:elan/domain/repositories/reading_repository.dart';
import 'package:elan/domain/repositories/user_repository.dart';
import 'package:elan/domain/usecases/questions/validate_answers.dart';
import 'package:elan/domain/usecases/streak/validate_streak.dart';

@GenerateNiceMocks([
  MockSpec<ReadingRepository>(),
  MockSpec<UserRepository>(),
])
import 'validate_answers_test.mocks.dart';

void main() {
  late ValidateAnswers validateAnswers;
  late MockReadingRepository mockReadingRepository;
  late MockUserRepository mockUserRepository;
  late ValidateStreak validateStreak;

  setUp(() {
    mockReadingRepository = MockReadingRepository();
    mockUserRepository = MockUserRepository();
    validateStreak = ValidateStreak(mockUserRepository);
    validateAnswers = ValidateAnswers(mockReadingRepository, validateStreak);
  });

  final testSession = ReadingSession(
    id: 'session-1',
    userId: 'user-1',
    segmentId: 'segment-1',
    date: DateTime.now(),
    startedAt: DateTime.now(),
  );

  final testUser = AppUser(
    uid: 'user-1',
    streak: 5,
    lastReadingDate: DateTime.now().subtract(const Duration(days: 1)),
  );

  group('ValidateAnswers', () {
    test('marks session as successful with 3/3 correct', () async {
      when(mockReadingRepository.updateSession(any))
          .thenAnswer((_) async {});
      when(mockUserRepository.updateUserFields(any, any))
          .thenAnswer((_) async {});

      final result = await validateAnswers(
        session: testSession,
        user: testUser,
        correctAnswers: 3,
      );

      expect(result.isSuccessful, true);
      expect(result.correctAnswers, 3);
    });

    test('marks session as failed with < 3 correct', () async {
      when(mockReadingRepository.updateSession(any))
          .thenAnswer((_) async {});
      when(mockUserRepository.updateUserFields(any, any))
          .thenAnswer((_) async {});

      final result = await validateAnswers(
        session: testSession,
        user: testUser,
        correctAnswers: 2,
      );

      expect(result.isSuccessful, false);
      expect(result.correctAnswers, 2);
    });
  });
}
