import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/reading_session.dart';

class ReadingSessionModel {
  final String id;
  final String userId;
  final String segmentId;
  final DateTime date;
  final DateTime startedAt;
  final DateTime? completedAt;
  final int questionsCorrect;
  final bool isSuccessful;

  const ReadingSessionModel({
    required this.id,
    required this.userId,
    required this.segmentId,
    required this.date,
    required this.startedAt,
    this.completedAt,
    this.questionsCorrect = 0,
    this.isSuccessful = false,
  });

  factory ReadingSessionModel.fromJson(Map<String, dynamic> json) {
    return ReadingSessionModel(
      id: json['id'] as String,
      userId: json['userId'] as String,
      segmentId: json['segmentId'] as String,
      date: (json['date'] as Timestamp).toDate(),
      startedAt: (json['startedAt'] as Timestamp).toDate(),
      completedAt: json['completedAt'] != null
          ? (json['completedAt'] as Timestamp).toDate()
          : null,
      questionsCorrect: json['questionsCorrect'] as int? ?? 0,
      isSuccessful: json['isSuccessful'] as bool? ?? false,
    );
  }

  factory ReadingSessionModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ReadingSessionModel.fromJson({'id': doc.id, ...data});
  }

  factory ReadingSessionModel.fromEntity(ReadingSession session) {
    return ReadingSessionModel(
      id: session.id,
      userId: session.userId,
      segmentId: session.segmentId,
      date: session.date,
      startedAt: session.startedAt,
      completedAt: session.completedAt,
      questionsCorrect: session.questionsCorrect,
      isSuccessful: session.isSuccessful,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'segmentId': segmentId,
      'date': Timestamp.fromDate(date),
      'startedAt': Timestamp.fromDate(startedAt),
      'completedAt': completedAt != null
          ? Timestamp.fromDate(completedAt!)
          : null,
      'questionsCorrect': questionsCorrect,
      'isSuccessful': isSuccessful,
    };
  }

  ReadingSession toEntity() {
    return ReadingSession(
      id: id,
      userId: userId,
      segmentId: segmentId,
      date: date,
      startedAt: startedAt,
      completedAt: completedAt,
      questionsCorrect: questionsCorrect,
      isSuccessful: isSuccessful,
    );
  }
}
