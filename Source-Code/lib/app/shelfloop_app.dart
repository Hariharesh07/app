import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import '../features/shelf/domain/usecases/get_shelf_books.dart';
import '../features/shelf/presentation/pages/splash_page.dart';

class ShelfLoopApp extends StatelessWidget {
  const ShelfLoopApp({required this.getShelfBooks, super.key});

  final GetShelfBooks getShelfBooks;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ShelfLoop',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: ShelfLoopSplash(getShelfBooks: getShelfBooks),
    );
  }
}
