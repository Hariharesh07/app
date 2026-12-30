import '../../domain/entities/book.dart';
import '../../domain/repositories/shelf_repository.dart';
import '../datasources/sample_book_data_source.dart';

class ShelfRepositoryImpl implements ShelfRepository {
  const ShelfRepositoryImpl(this._dataSource);

  final SampleBookDataSource _dataSource;

  @override
  Future<List<Book>> getBooks() => _dataSource.fetchBooks();
}
