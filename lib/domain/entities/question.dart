class Question {
  final String id;
  final String segmentId;
  final String questionText;
  final String correctAnswer;
  final List<String> options;
  final String? excerpt;

  const Question({
    required this.id,
    required this.segmentId,
    required this.questionText,
    required this.correctAnswer,
    required this.options,
    this.excerpt,
  });
}
