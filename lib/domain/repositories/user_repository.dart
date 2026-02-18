import '../entities/user.dart';

abstract class UserRepository {
  Future<AppUser?> getUser(String uid);
  Stream<AppUser?> watchUser(String uid);
  Future<void> createUser(AppUser user);
  Future<void> updateUser(AppUser user);
  Future<void> updateUserFields(String uid, Map<String, dynamic> fields);
}
