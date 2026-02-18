class ReadingSession {
  final String id;
  final String userId;
  final String segmentId;
  final DateTime date;
  final DateTime startedAt;
  final DateTime? completedAt;
  final int questionsCorrect;
  final bool isSuccessful;

  const ReadingSession({
    required this.id,
    required this.userId,
    required this.segmentId,
    required this.date,
    required this.startedAt,
    this.completedAt,
    this.questionsCorrect = 0,
    this.isSuccessful = false,
  });

  ReadingSession copyWith({
    String? id,
    String? userId,
    String? segmentId,
    DateTime? date,
    DateTime? startedAt,
    DateTime? completedAt,
    int? questionsCorrect,
    bool? isSuccessful,
  }) {
    return ReadingSession(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      segmentId: segmentId ?? this.segmentId,
      date: date ?? this.date,
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
      questionsCorrect: questionsCorrect ?? this.questionsCorrect,
      isSuccessful: isSuccessful ?? this.isSuccessful,
    );
  }
}
