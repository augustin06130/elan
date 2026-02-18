import 'package:cloud_functions/cloud_functions.dart';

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
  Future<List<Question>> generateQuestions(String segmentId) async {
    final callable = FirebaseFunctions.instanceFor(region: 'europe-west1')
        .httpsCallable('generateQuestions');

    final result = await callable.call<Map<String, dynamic>>(
      {'segmentId': segmentId},
    );

    final data = result.data;
    final questions = (data['questions'] as List<dynamic>)
        .map((q) => QuestionModel.fromJson(q as Map<String, dynamic>))
        .map((model) => model.toEntity())
        .toList();

    return questions;
  }

  @override
  Future<void> saveQuestions(String segmentId, List<Question> questions) {
    final models = questions.map((q) => QuestionModel.fromEntity(q)).toList();
    return _datasource.saveQuestions(segmentId, models);
  }
}
