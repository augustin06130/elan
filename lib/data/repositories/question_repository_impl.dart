import '../../domain/entities/question.dart';
import '../../domain/repositories/question_repository.dart';
import '../datasources/question_datasource.dart';
import '../models/question_model.dart';

class QuestionRepositoryImpl implements QuestionRepository {
  final QuestionDatasource _datasource;

  QuestionRepositoryImpl(this._datasource);

  @override
  Future<List<Question>> getQuestionsForSegment(String segmentId) async {
    final models = await _datasource.getQuestionsForSegment(segmentId);
    return models.map((model) => model.toEntity()).toList();
  }

  @override
  Future<List<Question>> generateQuestions(String segmentId) {
    // TODO: Call Cloud Functions to generate questions via AI
    throw UnimplementedError(
      'generateQuestions is not yet implemented. '
      'This will call a Cloud Function to generate questions for segment $segmentId.',
    );
  }

  @override
  Future<void> saveQuestions(String segmentId, List<Question> questions) {
    final models = questions.map((q) => QuestionModel.fromEntity(q)).toList();
    return _datasource.saveQuestions(segmentId, models);
  }
}
