import '../entities/book.dart';

abstract interface class ShelfRepository {
  Future<List<Book>> getBooks();
}
