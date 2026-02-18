import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/book.dart';

class BookModel {
  final String id;
  final String title;
  final String author;
  final String description;
  final String genre;
  final int segmentCount;

  const BookModel({
    required this.id,
    required this.title,
    required this.author,
    required this.description,
    required this.genre,
    required this.segmentCount,
  });

  factory BookModel.fromJson(Map<String, dynamic> json) {
    return BookModel(
      id: json['id'] as String,
      title: json['title'] as String,
      author: json['author'] as String,
      description: json['description'] as String,
      genre: json['genre'] as String,
      segmentCount: json['segmentCount'] as int,
    );
  }

  factory BookModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return BookModel.fromJson({'id': doc.id, ...data});
  }

  factory BookModel.fromEntity(Book book) {
    return BookModel(
      id: book.id,
      title: book.title,
      author: book.author,
      description: book.description,
      genre: book.genre,
      segmentCount: book.segmentCount,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'author': author,
      'description': description,
      'genre': genre,
      'segmentCount': segmentCount,
    };
  }

  Book toEntity() {
    return Book(
      id: id,
      title: title,
      author: author,
      description: description,
      genre: genre,
      segmentCount: segmentCount,
    );
  }
}
