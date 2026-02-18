import '../entities/book.dart';

abstract class BookRepository {
  Future<List<Book>> getAllBooks();
  Future<Book?> getBook(String bookId);
  Future<Book> getRandomBook();
}
