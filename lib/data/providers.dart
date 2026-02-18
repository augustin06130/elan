import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/entities/reading_session.dart';
import '../domain/entities/user.dart';
import '../domain/repositories/auth_repository.dart';
import '../domain/repositories/user_repository.dart';
import '../domain/repositories/book_repository.dart';
import '../domain/repositories/reading_repository.dart';
import '../domain/repositories/question_repository.dart';
import '../domain/usecases/auth/sign_in_anonymously.dart';
import '../domain/usecases/auth/sign_in_with_google.dart';
import '../domain/usecases/auth/sign_in_with_apple.dart';
import '../domain/usecases/reading/start_reading_session.dart';
import '../domain/usecases/reading/complete_reading_session.dart';
import '../domain/usecases/questions/get_questions_for_segment.dart';
import '../domain/usecases/questions/validate_answers.dart';
import '../domain/usecases/streak/validate_streak.dart';
import '../domain/usecases/streak/get_streak_info.dart';
import 'datasources/auth_datasource.dart';
import 'datasources/user_datasource.dart';
import 'datasources/book_datasource.dart';
import 'datasources/segment_datasource.dart';
import 'datasources/reading_session_datasource.dart';
import 'datasources/question_datasource.dart';
import 'repositories/auth_repository_impl.dart';
import 'repositories/user_repository_impl.dart';
import 'repositories/book_repository_impl.dart';
import 'repositories/reading_repository_impl.dart';
import 'repositories/question_repository_impl.dart';

// ─── Datasources ───────────────────────────────────────────

final authDatasourceProvider = Provider<AuthDatasource>((ref) {
  return AuthDatasource();
});

final userDatasourceProvider = Provider<UserDatasource>((ref) {
  return UserDatasource();
});

final bookDatasourceProvider = Provider<BookDatasource>((ref) {
  return BookDatasource();
});

final segmentDatasourceProvider = Provider<SegmentDatasource>((ref) {
  return SegmentDatasource();
});

final readingSessionDatasourceProvider =
    Provider<ReadingSessionDatasource>((ref) {
  return ReadingSessionDatasource();
});

final questionDatasourceProvider = Provider<QuestionDatasource>((ref) {
  return QuestionDatasource();
});

// ─── Repositories ──────────────────────────────────────────

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(ref.watch(authDatasourceProvider));
});

final userRepositoryProvider = Provider<UserRepository>((ref) {
  return UserRepositoryImpl(ref.watch(userDatasourceProvider));
});

final bookRepositoryProvider = Provider<BookRepository>((ref) {
  return BookRepositoryImpl(ref.watch(bookDatasourceProvider));
});

final readingRepositoryProvider = Provider<ReadingRepository>((ref) {
  return ReadingRepositoryImpl(
    ref.watch(segmentDatasourceProvider),
    ref.watch(readingSessionDatasourceProvider),
  );
});

final questionRepositoryProvider = Provider<QuestionRepository>((ref) {
  return QuestionRepositoryImpl(ref.watch(questionDatasourceProvider));
});

// ─── Auth State ────────────────────────────────────────────

final authStateProvider = StreamProvider<AppUser?>((ref) {
  return ref.watch(authRepositoryProvider).authStateChanges;
});

// ─── Current User (Firestore) ──────────────────────────────

final currentUserProvider = StreamProvider<AppUser?>((ref) {
  final authUser = ref.watch(authStateProvider).valueOrNull;
  if (authUser == null) return Stream.value(null);
  return ref.watch(userRepositoryProvider).watchUser(authUser.uid);
});

// ─── Active Session ────────────────────────────────────────

final activeSessionProvider = StateProvider<ReadingSession?>((ref) => null);

// ─── Use Cases ─────────────────────────────────────────────

final signInAnonymouslyProvider = Provider<SignInAnonymously>((ref) {
  return SignInAnonymously(
    ref.watch(authRepositoryProvider),
    ref.watch(userRepositoryProvider),
  );
});

final signInWithGoogleProvider = Provider<SignInWithGoogle>((ref) {
  return SignInWithGoogle(
    ref.watch(authRepositoryProvider),
    ref.watch(userRepositoryProvider),
  );
});

final signInWithAppleProvider = Provider<SignInWithApple>((ref) {
  return SignInWithApple(
    ref.watch(authRepositoryProvider),
    ref.watch(userRepositoryProvider),
  );
});

final startReadingSessionProvider = Provider<StartReadingSession>((ref) {
  return StartReadingSession(
    ref.watch(readingRepositoryProvider),
    ref.watch(userRepositoryProvider),
  );
});

final completeReadingSessionProvider = Provider<CompleteReadingSession>((ref) {
  return CompleteReadingSession(ref.watch(readingRepositoryProvider));
});

final getQuestionsForSegmentProvider =
    Provider<GetQuestionsForSegment>((ref) {
  return GetQuestionsForSegment(ref.watch(questionRepositoryProvider));
});

final validateStreakProvider = Provider<ValidateStreak>((ref) {
  return ValidateStreak(ref.watch(userRepositoryProvider));
});

final validateAnswersProvider = Provider<ValidateAnswers>((ref) {
  return ValidateAnswers(
    ref.watch(readingRepositoryProvider),
    ref.watch(validateStreakProvider),
  );
});

final getStreakInfoProvider = Provider<GetStreakInfo>((ref) {
  return GetStreakInfo();
});
