import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/question_model.dart';

class QuestionDatasource {
  final FirebaseFirestore _firestore;

  QuestionDatasource({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _collection =>
      _firestore.collection('questions');

  Future<List<QuestionModel>> getQuestionsForSegment(String segmentId) async {
    final doc = await _collection.doc(segmentId).get();
    if (!doc.exists) return [];
    final data = doc.data()!;
    final questions = data['questions'] as List<dynamic>? ?? [];
    return questions
        .map((q) => QuestionModel.fromJson(q as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveQuestions(
      String segmentId, List<QuestionModel> questions) {
    return _collection.doc(segmentId).set({
      'questions': questions.map((q) => q.toJson()).toList(),
    });
  }
}
