import 'dart:ui' show Size;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shelfloop/app/shelfloop_app.dart';
import 'package:shelfloop/features/shelf/data/datasources/sample_book_data_source.dart';
import 'package:shelfloop/features/shelf/data/repositories/shelf_repository_impl.dart';
import 'package:shelfloop/features/shelf/domain/usecases/get_shelf_books.dart';

void main() {
  testWidgets('ShelfLoop shows a responsive shelf with sample books', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ShelfLoopApp(
        getShelfBooks: GetShelfBooks(
          ShelfRepositoryImpl(SampleBookDataSource()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('ShelfLoop'), findsOneWidget);
    expect(find.text('Your shelf'), findsOneWidget);
    expect(find.text('Atomic Habits'), findsWidgets);
    expect(find.text('My shelf'), findsOneWidget);
  });

  testWidgets('mobile navigation switches to a feature placeholder', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ShelfLoopApp(
        getShelfBooks: GetShelfBooks(
          ShelfRepositoryImpl(SampleBookDataSource()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Discover').last);
    await tester.pumpAndSettle();

    expect(
      find.text('This part of ShelfLoop is ready for your next feature.'),
      findsOneWidget,
    );
  });
}
