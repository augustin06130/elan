import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/book_model.dart';

class BookDatasource {
  final FirebaseFirestore _firestore;

  BookDatasource({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _collection =>
      _firestore.collection('books');

  Future<List<BookModel>> getAllBooks() async {
    final snapshot = await _collection.get();
    return snapshot.docs
        .map((doc) => BookModel.fromFirestore(doc))
        .toList();
  }

  Future<BookModel?> getBook(String bookId) async {
    final doc = await _collection.doc(bookId).get();
    if (!doc.exists) return null;
    return BookModel.fromFirestore(doc);
  }
}
