import '../../domain/entities/reading_session.dart';
import '../../domain/entities/segment.dart';
import '../../domain/repositories/reading_repository.dart';
import '../datasources/reading_session_datasource.dart';
import '../datasources/segment_datasource.dart';
import '../models/reading_session_model.dart';

class ReadingRepositoryImpl implements ReadingRepository {
  final SegmentDatasource _segmentDatasource;
  final ReadingSessionDatasource _readingSessionDatasource;

  ReadingRepositoryImpl(this._segmentDatasource, this._readingSessionDatasource);

  @override
  Future<Segment> getSegment(String segmentId) async {
    final model = await _segmentDatasource.getSegment(segmentId);
    if (model == null) {
      throw StateError('Segment not found: $segmentId');
    }
    return model.toEntity();
  }

  @override
  Future<Segment> getSegmentByIndex(String bookId, int segmentIndex) async {
    final model = await _segmentDatasource.getSegmentByIndex(bookId, segmentIndex);
    if (model == null) {
      throw StateError('Segment not found for book $bookId at index $segmentIndex');
    }
    return model.toEntity();
  }

  @override
  Future<Segment> getRandomSegment() async {
    final model = await _segmentDatasource.getRandomSegment();
    return model.toEntity();
  }

  @override
  Future<ReadingSession> createSession(ReadingSession session) async {
    final model = ReadingSessionModel.fromEntity(session);
    final id = await _readingSessionDatasource.createSession(model);
    return session.copyWith(id: id);
  }

  @override
  Future<void> updateSession(ReadingSession session) {
    final model = ReadingSessionModel.fromEntity(session);
    return _readingSessionDatasource.updateSession(model);
  }

  @override
  Future<ReadingSession?> getTodaySession(String userId) async {
    final model = await _readingSessionDatasource.getTodaySession(userId);
    return model?.toEntity();
  }

  @override
  Future<List<ReadingSession>> getUserSessions(String userId) async {
    final models = await _readingSessionDatasource.getUserSessions(userId);
    return models.map((model) => model.toEntity()).toList();
  }
}
