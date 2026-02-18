import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/reading_session_model.dart';

class ReadingSessionDatasource {
  final FirebaseFirestore _firestore;

  ReadingSessionDatasource({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _collection =>
      _firestore.collection('readingSessions');

  Future<String> createSession(ReadingSessionModel session) async {
    final doc = await _collection.add(session.toJson());
    return doc.id;
  }

  Future<void> updateSession(ReadingSessionModel session) {
    return _collection.doc(session.id).update(session.toJson());
  }

  Future<ReadingSessionModel?> getTodaySession(String userId) async {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    final snapshot = await _collection
        .where('userId', isEqualTo: userId)
        .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
        .where('date', isLessThan: Timestamp.fromDate(endOfDay))
        .limit(1)
        .get();

    if (snapshot.docs.isEmpty) return null;
    return ReadingSessionModel.fromFirestore(snapshot.docs.first);
  }

  Future<List<ReadingSessionModel>> getUserSessions(String userId) async {
    final snapshot = await _collection
        .where('userId', isEqualTo: userId)
        .orderBy('date', descending: true)
        .get();

    return snapshot.docs
        .map((doc) => ReadingSessionModel.fromFirestore(doc))
        .toList();
  }
}
