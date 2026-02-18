import '../../entities/user.dart';
import '../../repositories/auth_repository.dart';
import '../../repositories/user_repository.dart';

class SignInAnonymously {
  final AuthRepository _authRepository;
  final UserRepository _userRepository;

  SignInAnonymously(this._authRepository, this._userRepository);

  Future<AppUser> call() async {
    final authUser = await _authRepository.signInAnonymously();

    // Check if user doc exists, create if not
    final existingUser = await _userRepository.getUser(authUser.uid);
    if (existingUser == null) {
      final newUser = AppUser(uid: authUser.uid);
      await _userRepository.createUser(newUser);
      return newUser;
    }

    return existingUser;
  }
}
