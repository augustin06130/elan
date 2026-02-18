import '../../entities/reading_session.dart';
import '../../entities/segment.dart';
import '../../entities/user.dart';
import '../../repositories/reading_repository.dart';
import '../../repositories/user_repository.dart';

class AlreadyReadTodayException implements Exception {
  @override
  String toString() => 'Vous avez déjà lu aujourd\'hui. Revenez demain !';
}

class StartReadingSessionResult {
  final ReadingSession session;
  final Segment segment;

  const StartReadingSessionResult({
    required this.session,
    required this.segment,
  });
}

class StartReadingSession {
  final ReadingRepository _readingRepository;
  final UserRepository _userRepository;

  StartReadingSession(this._readingRepository, this._userRepository);

  Future<StartReadingSessionResult> call(AppUser user) async {
    // Check if there's already a session today
    final existingSession =
        await _readingRepository.getTodaySession(user.uid);
    if (existingSession != null) {
      // Free users: cannot start a new session if today's is already completed
      if (!user.isPremium && existingSession.completedAt != null) {
        throw AlreadyReadTodayException();
      }
      final segment =
          await _readingRepository.getSegment(existingSession.segmentId);
      return StartReadingSessionResult(
          session: existingSession, segment: segment);
    }

    // Get segment based on user type
    Segment segment;
    if (user.isPremium && user.currentBookId != null) {
      // Premium: next segment from chosen book
      segment = await _readingRepository.getSegmentByIndex(
        user.currentBookId!,
        user.currentSegmentIndex,
      );
    } else {
      // Free: random segment
      segment = await _readingRepository.getRandomSegment();
    }

    // Create session
    final now = DateTime.now();
    final session = ReadingSession(
      id: '',
      userId: user.uid,
      segmentId: segment.id,
      date: now,
      startedAt: now,
    );

    final createdSession = await _readingRepository.createSession(session);

    // If premium, advance segment index
    if (user.isPremium && user.currentBookId != null) {
      await _userRepository.updateUserFields(user.uid, {
        'currentSegmentIndex': user.currentSegmentIndex + 1,
      });
    }

    return StartReadingSessionResult(
      session: createdSession,
      segment: segment,
    );
  }
}
