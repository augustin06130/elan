import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/user_model.dart';

class UserDatasource {
  final FirebaseFirestore _firestore;

  UserDatasource({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _collection =>
      _firestore.collection('users');

  Future<UserModel?> getUser(String uid) async {
    final doc = await _collection.doc(uid).get();
    if (!doc.exists) return null;
    return UserModel.fromFirestore(doc);
  }

  Stream<UserModel?> watchUser(String uid) {
    return _collection.doc(uid).snapshots().map((doc) {
      if (!doc.exists) return null;
      return UserModel.fromFirestore(doc);
    });
  }

  Future<void> createUser(UserModel user) {
    return _collection.doc(user.uid).set(user.toJson());
  }

  Future<void> updateUser(UserModel user) {
    return _collection.doc(user.uid).update(user.toJson());
  }

  Future<void> updateUserFields(String uid, Map<String, dynamic> fields) {
    return _collection.doc(uid).update(fields);
  }
}
