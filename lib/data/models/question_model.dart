import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/question.dart';

class QuestionModel {
  final String id;
  final String segmentId;
  final String questionText;
  final String correctAnswer;
  final List<String> options;
  final String? excerpt;

  const QuestionModel({
    required this.id,
    required this.segmentId,
    required this.questionText,
    required this.correctAnswer,
    required this.options,
    this.excerpt,
  });

  factory QuestionModel.fromJson(Map<String, dynamic> json) {
    return QuestionModel(
      id: json['id'] as String,
      segmentId: json['segmentId'] as String,
      questionText: json['questionText'] as String,
      correctAnswer: json['correctAnswer'] as String,
      options: List<String>.from(json['options'] as List),
      excerpt: json['excerpt'] as String?,
    );
  }

  factory QuestionModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return QuestionModel.fromJson({'id': doc.id, ...data});
  }

  factory QuestionModel.fromEntity(Question question) {
    return QuestionModel(
      id: question.id,
      segmentId: question.segmentId,
      questionText: question.questionText,
      correctAnswer: question.correctAnswer,
      options: List<String>.from(question.options),
      excerpt: question.excerpt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'segmentId': segmentId,
      'questionText': questionText,
      'correctAnswer': correctAnswer,
      'options': options,
      if (excerpt != null) 'excerpt': excerpt,
    };
  }

  Question toEntity() {
    return Question(
      id: id,
      segmentId: segmentId,
      questionText: questionText,
      correctAnswer: correctAnswer,
      options: List<String>.from(options),
      excerpt: excerpt,
    );
  }
}
