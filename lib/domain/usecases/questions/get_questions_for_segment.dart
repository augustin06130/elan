import '../../entities/question.dart';
import '../../entities/user.dart';
import '../../repositories/question_repository.dart';

class GetQuestionsForSegment {
  final QuestionRepository _questionRepository;

  GetQuestionsForSegment(this._questionRepository);

  Future<List<Question>> call({
    required String segmentId,
    required AppUser user,
  }) async {
    // Try to get pre-generated questions first
    final existing =
        await _questionRepository.getQuestionsForSegment(segmentId);
    if (existing.isNotEmpty) return existing;

    // Premium users: generate via AI
    if (user.isPremium) {
      final generated = await _questionRepository.generateQuestions(segmentId);
      await _questionRepository.saveQuestions(segmentId, generated);
      return generated;
    }

    // Free users: no questions available (should not happen with pre-seeded data)
    return [];
  }
}
