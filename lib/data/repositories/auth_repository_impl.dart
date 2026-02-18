import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthDatasource _datasource;

  AuthRepositoryImpl(this._datasource);

  @override
  Stream<AppUser?> get authStateChanges {
    return _datasource.authStateChanges.map((firebaseUser) {
      if (firebaseUser == null) return null;
      return AppUser(uid: firebaseUser.uid);
    });
  }

  @override
  AppUser? get currentUser {
    final firebaseUser = _datasource.currentUser;
    if (firebaseUser == null) return null;
    return AppUser(uid: firebaseUser.uid);
  }

  @override
  Future<AppUser> signInAnonymously() async {
    final credential = await _datasource.signInAnonymously();
    return AppUser(uid: credential.user!.uid);
  }

  @override
  Future<AppUser> signInWithGoogle() async {
    final credential = await _datasource.signInWithGoogle();
    return AppUser(uid: credential.user!.uid);
  }

  @override
  Future<AppUser> signInWithApple() async {
    final credential = await _datasource.signInWithApple();
    return AppUser(uid: credential.user!.uid);
  }

  @override
  Future<void> signOut() => _datasource.signOut();
}
