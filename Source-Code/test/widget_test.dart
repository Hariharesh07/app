import 'dart:ui' show Size;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shelfloop/app/shelfloop_app.dart';
import 'package:shelfloop/features/shelf/data/datasources/sample_book_data_source.dart';
import 'package:shelfloop/features/shelf/data/repositories/shelf_repository_impl.dart';
import 'package:shelfloop/features/shelf/domain/usecases/get_shelf_books.dart';
import 'package:shelfloop/features/auth/presentation/pages/auth_entry_page.dart';

void main() {
  testWidgets('onboarding advances through topics to account selection', (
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

    expect(find.text('Welcome to ShelfLoop'), findsOneWidget);
    expect(find.text('Student & community'), findsOneWidget);
    expect(find.text('Administrator'), findsOneWidget);
  });

  testWidgets('Skip opens account selection and admin gets a distinct login', (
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
    await tester.tap(find.text('Administrator'));
    await tester.pumpAndSettle();

    expect(find.text('Admin sign in'), findsOneWidget);
    expect(find.text('Administrator').last, findsOneWidget);
    expect(find.byKey(const ValueKey('login-email')), findsOneWidget);
    expect(find.byKey(const ValueKey('login-password')), findsOneWidget);
  });

  testWidgets('user login validates fields and supports password visibility', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(home: RoleLoginPage(role: AccountRole.student)),
    );

    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('Please enter your email address.'), findsOneWidget);
    expect(find.text('Please enter your password.'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('login-email')),
      'not-an-email',
    );
    await tester.enterText(
      find.byKey(const ValueKey('login-password')),
      'tiny',
    );
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    expect(
      find.text('That email doesn’t look quite right. Check it and try again.'),
      findsOneWidget,
    );
    expect(
      find.text('Use at least 8 characters for your password.'),
      findsOneWidget,
    );

    expect(find.byType(TextField).last.obscureText, isTrue);
    await tester.tap(find.byTooltip('Show password'));
    await tester.pumpAndSettle();
    expect(find.byType(TextField).last.obscureText, isFalse);
  });
}

ShelfLoopApp _createApp() {
  return ShelfLoopApp(
    getShelfBooks: GetShelfBooks(ShelfRepositoryImpl(SampleBookDataSource())),
  );
}
