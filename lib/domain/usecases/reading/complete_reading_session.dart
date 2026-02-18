import '../../entities/reading_session.dart';
import '../../repositories/reading_repository.dart';

class CompleteReadingSession {
  final ReadingRepository _readingRepository;

  CompleteReadingSession(this._readingRepository);

  Future<ReadingSession> call(ReadingSession session) async {
    final completedSession = session.copyWith(
      completedAt: DateTime.now(),
    );
    await _readingRepository.updateSession(completedSession);
    return completedSession;
  }
}
