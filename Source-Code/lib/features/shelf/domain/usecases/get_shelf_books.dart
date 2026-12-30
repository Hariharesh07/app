import '../entities/book.dart';
import '../repositories/shelf_repository.dart';

class GetShelfBooks {
  const GetShelfBooks(this._repository);

  final ShelfRepository _repository;

  Future<List<Book>> call() => _repository.getBooks();
}
