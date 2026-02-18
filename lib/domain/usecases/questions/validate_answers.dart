import '../../../core/constants/app_constants.dart';
import '../../entities/reading_session.dart';
import '../../entities/user.dart';
import '../../repositories/reading_repository.dart';
import '../streak/validate_streak.dart';

class ValidateAnswersResult {
  final int correctAnswers;
  final bool isSuccessful;
  final AppUser updatedUser;

  const ValidateAnswersResult({
    required this.correctAnswers,
    required this.isSuccessful,
    required this.updatedUser,
  });
}

class ValidateAnswers {
  final ReadingRepository _readingRepository;
  final ValidateStreak _validateStreak;

  ValidateAnswers(this._readingRepository, this._validateStreak);

  Future<ValidateAnswersResult> call({
    required ReadingSession session,
    required AppUser user,
    required int correctAnswers,
  }) async {
    final isSuccessful =
        correctAnswers >= AppConstants.requiredCorrectAnswers;

    // Update session with results
    final updatedSession = session.copyWith(
      questionsCorrect: correctAnswers,
      isSuccessful: isSuccessful,
    );
    await _readingRepository.updateSession(updatedSession);

    // Validate streak
    final updatedUser = await _validateStreak(
      user: user,
      questionsCorrect: correctAnswers,
    );

    return ValidateAnswersResult(
      correctAnswers: correctAnswers,
      isSuccessful: isSuccessful,
      updatedUser: updatedUser,
    );
  }
}
