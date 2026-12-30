import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shelfloop/app/shelfloop_app.dart';
import 'package:shelfloop/features/shelf/data/datasources/sample_book_data_source.dart';
import 'package:shelfloop/features/shelf/data/repositories/shelf_repository_impl.dart';
import 'package:shelfloop/features/shelf/domain/usecases/get_shelf_books.dart';
import 'package:shelfloop/features/auth/presentation/pages/auth_entry_page.dart';
import 'package:shelfloop/features/auth/presentation/pages/registration_page.dart';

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

    final passwordField = find.descendant(
      of: find.byKey(const ValueKey('login-password')),
      matching: find.byType(TextField),
    );
    expect(tester.widget<TextField>(passwordField).obscureText, isTrue);
    await tester.tap(find.byTooltip('Show password'));
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(passwordField).obscureText, isFalse);

    await tester.enterText(
      find.byKey(const ValueKey('login-email')),
      'reader@example.com',
    );
    await tester.enterText(
      find.byKey(const ValueKey('login-password')),
      'valid-pass-123',
    );
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('auth-feedback')), findsOneWidget);
    expect(find.textContaining('not sent or saved'), findsOneWidget);
  });

  testWidgets(
    'registration navigation validates details and returns to sign in',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 1200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(home: RoleLoginPage(role: AccountRole.student)),
      );
      await tester.tap(find.text('Create account'));
      await tester.pumpAndSettle();

      expect(find.byType(RegistrationPage), findsOneWidget);
      expect(find.text('Join the loop'), findsOneWidget);
      for (final key in [
        'registration-name',
        'registration-email',
        'registration-phone',
        'registration-password',
        'registration-city',
      ]) {
        expect(find.byKey(ValueKey(key)), findsOneWidget);
      }

      await tester.ensureVisible(find.text('Create my account'));
      await tester.tap(find.text('Create my account'));
      await tester.pumpAndSettle();
      expect(find.text('Please enter your name.'), findsOneWidget);
      expect(find.text('Please enter your email address.'), findsOneWidget);
      expect(find.text('Please enter your phone number.'), findsOneWidget);
      expect(find.text('Please create a password.'), findsOneWidget);
      expect(find.text('Please enter your city.'), findsOneWidget);

      await tester.enterText(
        find.byKey(const ValueKey('registration-name')),
        'Riley Reader',
      );
      await tester.enterText(
        find.byKey(const ValueKey('registration-email')),
        'riley@example.com',
      );
      await tester.enterText(
        find.byKey(const ValueKey('registration-phone')),
        '12ab',
      );
      await tester.enterText(
        find.byKey(const ValueKey('registration-password')),
        'shelfloop2026',
      );
      await tester.enterText(
        find.byKey(const ValueKey('registration-city')),
        'Riverdale',
      );
      await tester.ensureVisible(find.text('Create my account'));
      await tester.tap(find.text('Create my account'));
      await tester.pumpAndSettle();
      expect(
        find.text('Enter a phone number with 7 to 15 digits.'),
        findsOneWidget,
      );

      await tester.enterText(
        find.byKey(const ValueKey('registration-phone')),
        '+1 555 123 4567',
      );
      await tester.ensureVisible(find.text('Create my account'));
      await tester.tap(find.text('Create my account'));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('registration-feedback')),
        findsOneWidget,
      );
      expect(find.textContaining('not sent or saved'), findsOneWidget);

      await tester.ensureVisible(find.text('Already have an account? Sign in'));
      await tester.tap(find.text('Already have an account? Sign in'));
      await tester.pumpAndSettle();
      expect(find.text('Welcome back'), findsOneWidget);
    },
  );

  testWidgets('account selection opens registration directly and returns', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: AuthEntryPage(
          getShelfBooks: GetShelfBooks(
            ShelfRepositoryImpl(SampleBookDataSource()),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Create a community account'));
    await tester.pumpAndSettle();
    expect(find.byType(RegistrationPage), findsOneWidget);
    expect(find.text('Join the loop'), findsOneWidget);

    await tester.tap(find.byTooltip('Back to sign in'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome to ShelfLoop'), findsOneWidget);
  });
}

ShelfLoopApp _createApp() {
  return ShelfLoopApp(
    getShelfBooks: GetShelfBooks(ShelfRepositoryImpl(SampleBookDataSource())),
  );
}
