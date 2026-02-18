import '../../domain/entities/user.dart';
import '../../domain/repositories/user_repository.dart';
import '../datasources/user_datasource.dart';
import '../models/user_model.dart';

class UserRepositoryImpl implements UserRepository {
  final UserDatasource _datasource;

  UserRepositoryImpl(this._datasource);

  @override
  Future<AppUser?> getUser(String uid) async {
    final model = await _datasource.getUser(uid);
    return model?.toEntity();
  }

  @override
  Stream<AppUser?> watchUser(String uid) {
    return _datasource.watchUser(uid).map((model) => model?.toEntity());
  }

  @override
  Future<void> createUser(AppUser user) {
    final model = UserModel.fromEntity(user);
    return _datasource.createUser(model);
  }

  @override
  Future<void> updateUser(AppUser user) {
    final model = UserModel.fromEntity(user);
    return _datasource.updateUser(model);
  }

  @override
  Future<void> updateUserFields(String uid, Map<String, dynamic> fields) {
    return _datasource.updateUserFields(uid, fields);
  }
}
