import 'package:flutter/widgets.dart';

import 'app/shelfloop_app.dart';
import 'features/shelf/data/datasources/sample_book_data_source.dart';
import 'features/shelf/data/repositories/shelf_repository_impl.dart';
import 'features/shelf/domain/usecases/get_shelf_books.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  final getShelfBooks = GetShelfBooks(
    ShelfRepositoryImpl(SampleBookDataSource()),
  );

  runApp(ShelfLoopApp(getShelfBooks: getShelfBooks));
}
