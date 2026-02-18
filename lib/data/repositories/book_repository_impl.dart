import 'dart:math';

import '../../domain/entities/book.dart';
import '../../domain/repositories/book_repository.dart';
import '../datasources/book_datasource.dart';

class BookRepositoryImpl implements BookRepository {
  final BookDatasource _datasource;

  BookRepositoryImpl(this._datasource);

  @override
  Future<List<Book>> getAllBooks() async {
    final models = await _datasource.getAllBooks();
    return models.map((model) => model.toEntity()).toList();
  }

  @override
  Future<Book?> getBook(String bookId) async {
    final model = await _datasource.getBook(bookId);
    return model?.toEntity();
  }

  @override
  Future<Book> getRandomBook() async {
    final books = await getAllBooks();
    if (books.isEmpty) {
      throw StateError('No books found');
    }
    final random = Random();
    return books[random.nextInt(books.length)];
  }
}
