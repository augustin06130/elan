import '../entities/question.dart';

abstract class QuestionRepository {
  Future<List<Question>> getQuestionsForSegment(String segmentId);
  Future<List<Question>> generateQuestions(String segmentId);
  Future<void> saveQuestions(String segmentId, List<Question> questions);
}
