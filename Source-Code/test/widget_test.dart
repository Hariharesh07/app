import 'dart:ui' show Size;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shelfloop/app/shelfloop_app.dart';
import 'package:shelfloop/features/shelf/data/datasources/sample_book_data_source.dart';
import 'package:shelfloop/features/shelf/data/repositories/shelf_repository_impl.dart';
import 'package:shelfloop/features/shelf/domain/usecases/get_shelf_books.dart';

void main() {
  testWidgets('onboarding advances through all topics and starts the shelf', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_createApp());

    expect(find.text('Pass it on. Keep it in the loop.'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 2500));
    await tester.pumpAndSettle();

    expect(find.text('Uniforms deserve another school year.'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(
      find.text('Trade a textbook. Unlock a new chapter.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Give learning a free second life.'), findsOneWidget);

    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();

    expect(find.text('Your shelf'), findsOneWidget);
    expect(find.text('Atomic Habits'), findsWidgets);
  });

  testWidgets('mobile navigation switches to a feature placeholder', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_createApp());
    await tester.pump(const Duration(milliseconds: 2500));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Discover').last);
    await tester.pumpAndSettle();

    expect(
      find.text('This part of ShelfLoop is ready for your next feature.'),
      findsOneWidget,
    );
  });
}

ShelfLoopApp _createApp() {
  return ShelfLoopApp(
    getShelfBooks: GetShelfBooks(ShelfRepositoryImpl(SampleBookDataSource())),
  );
}
