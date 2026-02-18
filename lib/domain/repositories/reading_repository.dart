import '../entities/reading_session.dart';
import '../entities/segment.dart';

abstract class ReadingRepository {
  Future<Segment> getSegment(String segmentId);
  Future<Segment> getSegmentByIndex(String bookId, int segmentIndex);
  Future<Segment> getRandomSegment();
  Future<ReadingSession> createSession(ReadingSession session);
  Future<void> updateSession(ReadingSession session);
  Future<ReadingSession?> getTodaySession(String userId);
  Future<List<ReadingSession>> getUserSessions(String userId);
}
