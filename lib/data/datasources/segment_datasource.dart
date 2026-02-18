import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/segment_model.dart';

class SegmentDatasource {
  final FirebaseFirestore _firestore;

  SegmentDatasource({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _collection =>
      _firestore.collection('segments');

  Future<SegmentModel?> getSegment(String segmentId) async {
    final doc = await _collection.doc(segmentId).get();
    if (!doc.exists) return null;
    return SegmentModel.fromFirestore(doc);
  }

  Future<SegmentModel?> getSegmentByIndex(
      String bookId, int segmentIndex) async {
    final snapshot = await _collection
        .where('bookId', isEqualTo: bookId)
        .where('segmentIndex', isEqualTo: segmentIndex)
        .limit(1)
        .get();
    if (snapshot.docs.isEmpty) return null;
    return SegmentModel.fromFirestore(snapshot.docs.first);
  }

  Future<SegmentModel> getRandomSegment() async {
    final snapshot = await _collection.get();
    if (snapshot.docs.isEmpty) {
      throw StateError('No segments found');
    }
    final random = Random();
    final doc = snapshot.docs[random.nextInt(snapshot.docs.length)];
    return SegmentModel.fromFirestore(doc);
  }
}
