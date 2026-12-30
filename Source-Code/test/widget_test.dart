import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shelfloop/app/shelfloop_app.dart';
import 'package:shelfloop/features/auth/presentation/pages/auth_entry_page.dart';
import 'package:shelfloop/features/auth/presentation/pages/registration_page.dart';
import 'package:shelfloop/features/shelf/data/datasources/sample_marketplace_data_source.dart';
import 'package:shelfloop/features/shelf/data/repositories/marketplace_repository_impl.dart';
import 'package:shelfloop/features/shelf/domain/usecases/get_marketplace_listings.dart';
import 'package:shelfloop/features/shelf/presentation/pages/listing_detail_page.dart';
import 'package:shelfloop/features/shelf/presentation/pages/shelf_page.dart';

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
    expect(find.byKey(const ValueKey('login-role-admin')), findsOneWidget);
    expect(find.text('Demo Accounts'), findsOneWidget);
    expect(find.text('ShelfLoop Admin'), findsOneWidget);
    expect(find.byKey(const ValueKey('login-email')), findsOneWidget);
    expect(find.byKey(const ValueKey('login-password')), findsOneWidget);
  });

  testWidgets('admin dashboard reviews listings and exchange requests', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: AuthEntryPage(
          getMarketplaceListings: _createGetMarketplaceListings(),
        ),
      ),
    );
    await tester.tap(find.text('Administrator'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('login-role-normal-user')));
    await tester.pumpAndSettle();
    expect(find.text('Hariharesh'), findsOneWidget);
    expect(find.text('Arun'), findsOneWidget);
    expect(find.text('Priya'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('login-role-admin')));
    await tester.pumpAndSettle();
    final demoAdmin = find.byKey(
      const ValueKey('use-demo-account-shelfloop-admin'),
    );
    await tester.ensureVisible(demoAdmin);
    await tester.tap(demoAdmin);
    expect(
      tester
          .widget<TextFormField>(find.byKey(const ValueKey('login-email')))
          .controller!
          .text,
      'admin@shelfloop.com',
    );
    expect(
      tester
          .widget<TextFormField>(find.byKey(const ValueKey('login-password')))
          .controller!
          .text,
      'Admin@123',
    );
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();

    expect(find.text('ShelfLoop Admin'), findsOneWidget);
    expect(find.text('Community users'), findsOneWidget);
    expect(find.text('Total listings'), findsOneWidget);
    expect(find.text('Pending approval'), findsOneWidget);
    expect(find.text('Exchange requests'), findsNWidgets(2));
    final approvalsTab = find.byKey(const ValueKey('admin-section-approvals'));
    await tester.ensureVisible(approvalsTab);
    await tester.tap(approvalsTab);
    await tester.pumpAndSettle();
    expect(find.text('Product approvals'), findsNWidgets(2));
    expect(find.text('Pending 4'), findsOneWidget);

    final approveUniform = find.byKey(
      const ValueKey('approve-listing-school-uniform-set'),
    );
    await tester.ensureVisible(approveUniform);
    await tester.tap(approveUniform);
    await tester.pumpAndSettle();
    expect(find.text('Pending 3'), findsOneWidget);
    expect(find.text('Approved 3'), findsOneWidget);

    final rejectTextbook = find.byKey(
      const ValueKey('reject-listing-science-textbook'),
    );
    await tester.ensureVisible(rejectTextbook);
    await tester.tap(rejectTextbook);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('confirm-reject-listing')));
    await tester.pumpAndSettle();
    expect(find.text('Add a reason before rejecting.'), findsOneWidget);
    await tester.enterText(
      find.byKey(const ValueKey('admin-rejection-reason')),
      'Please add the edition and condition.',
    );
    await tester.tap(find.byKey(const ValueKey('confirm-reject-listing')));
    await tester.pumpAndSettle();
    expect(find.text('Pending 2'), findsOneWidget);
    expect(find.text('Rejected 2'), findsOneWidget);

    final overviewTab = find.byKey(const ValueKey('admin-section-overview'));
    await tester.ensureVisible(overviewTab);
    await tester.tap(overviewTab);
    await tester.pumpAndSettle();
    final acceptRequest = find.byKey(
      const ValueKey('accept-exchange-exchange-request-1'),
    );
    await tester.ensureVisible(acceptRequest);
    await tester.tap(acceptRequest);
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('admin-stat-value-exchange-requests')),
      findsOneWidget,
    );
    expect(
      tester
          .widget<Text>(
            find.byKey(const ValueKey('admin-stat-value-exchange-requests')),
          )
          .data,
      '1',
    );
    expect(find.text('Exchange request accepted'), findsOneWidget);

    final usersTab = find.byKey(const ValueKey('admin-section-users'));
    await tester.ensureVisible(usersTab);
    await tester.tap(usersTab);
    await tester.pumpAndSettle();
    expect(find.text('User management'), findsOneWidget);

    final userSearch = find.byKey(const ValueKey('admin-user-search'));
    await tester.enterText(userSearch, 'ananya@shelfloop.com');
    await tester.pumpAndSettle();
    expect(find.text('Ananya Rao'), findsOneWidget);
    expect(find.text('Rohan Mehta'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('suspend-user-ananya')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('confirm-suspend-user')));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('admin-user-status-ananya')))
          .data,
      'Suspended',
    );
    await tester.tap(find.byKey(const ValueKey('activate-user-ananya')));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('admin-user-status-ananya')))
          .data,
      'Active',
    );

    final reportsTab = find.byKey(const ValueKey('admin-section-reports'));
    await tester.ensureVisible(reportsTab);
    await tester.tap(reportsTab);
    await tester.pumpAndSettle();
    expect(find.text('Unclear hand-off arrangements'), findsOneWidget);
    await tester.tap(
      find.byKey(const ValueKey('resolve-report-complaint-handoff')),
    );
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('admin-report-complaint-handoff')),
        matching: find.text('Resolved'),
      ),
      findsOneWidget,
    );

    await tester.tap(
      find.byKey(const ValueKey('admin-report-filter-reported-products')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Navy school sweater'), findsOneWidget);
    final removeProduct = find.byKey(
      const ValueKey('remove-reported-product-product-uniform'),
    );
    await tester.ensureVisible(removeProduct);
    await tester.tap(removeProduct);
    await tester.pumpAndSettle();
    expect(
      find.text('Product moderation: Removed from listings'),
      findsOneWidget,
    );

    await tester.tap(
      find.byKey(const ValueKey('admin-report-filter-feedback-ratings')),
    );
    await tester.pumpAndSettle();
    expect(
      find.text('Friendly hand-off and the uniform was exactly as described.'),
      findsOneWidget,
    );
    final reviewFeedback = find.byKey(
      const ValueKey('review-feedback-feedback-kind-handoff'),
    );
    await tester.ensureVisible(reviewFeedback);
    await tester.tap(reviewFeedback);
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('admin-feedback-feedback-kind-handoff')),
        matching: find.text('Reviewed'),
      ),
      findsOneWidget,
    );
    final toggleFeedback = find.byKey(
      const ValueKey('toggle-feedback-feedback-kind-handoff'),
    );
    await tester.ensureVisible(toggleFeedback);
    await tester.tap(toggleFeedback);
    await tester.pumpAndSettle();
    expect(find.text('Feedback hidden by moderator.'), findsOneWidget);
  });

  testWidgets('user login validates fields and supports password visibility', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: RoleLoginPage(
          role: AccountRole.student,
          getMarketplaceListings: _createGetMarketplaceListings(),
        ),
      ),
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
    expect(
      find.text('Those credentials do not match a demo normal user account.'),
      findsOneWidget,
    );

    for (final account in [
      ('arun', 'arun@shelfloop.com'),
      ('priya', 'priya@shelfloop.com'),
    ]) {
      final useAccount = find.byKey(ValueKey('use-demo-account-${account.$1}'));
      await tester.ensureVisible(useAccount);
      await tester.tap(useAccount);
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<TextFormField>(find.byKey(const ValueKey('login-email')))
            .controller!
            .text,
        account.$2,
      );
      expect(
        tester
            .widget<TextFormField>(find.byKey(const ValueKey('login-password')))
            .controller!
            .text,
        'User@123',
      );
    }

    final useHariharesh = find.byKey(
      const ValueKey('use-demo-account-hariharesh'),
    );
    await tester.ensureVisible(useHariharesh);
    await tester.tap(useHariharesh);
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<TextFormField>(find.byKey(const ValueKey('login-email')))
          .controller!
          .text,
      'hariharesh@shelfloop.com',
    );
    expect(
      tester
          .widget<TextFormField>(find.byKey(const ValueKey('login-password')))
          .controller!
          .text,
      'User@123',
    );
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('Find your next good thing'), findsOneWidget);
  });

  testWidgets(
    'registration navigation validates details and returns to sign in',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 1200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          home: RoleLoginPage(
            role: AccountRole.student,
            getMarketplaceListings: _createGetMarketplaceListings(),
          ),
        ),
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
      expect(find.text('User sign in'), findsOneWidget);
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
          getMarketplaceListings: _createGetMarketplaceListings(),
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

  testWidgets('marketplace dashboard shows and filters featured listings', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(MaterialApp(home: _createShelfPage()));
    await tester.pumpAndSettle();

    expect(find.text('Good things find their next home.'), findsOneWidget);
    expect(find.byKey(const ValueKey('listing-search')), findsOneWidget);
    expect(find.text('Featured for you'), findsOneWidget);
    expect(find.text('Latest listings'), findsOneWidget);
    expect(find.text('School uniform set'), findsOneWidget);
    expect(find.text('English reader · Grade 6'), findsOneWidget);

    final searchField = find.byKey(const ValueKey('listing-search'));
    await tester.enterText(searchField, 'uni');
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('search-suggestion-uniforms')),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('search-suggestion-uniforms')));
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(searchField).controller!.text, 'Uniforms');
    expect(
      find.byKey(const ValueKey('search-suggestion-uniforms')),
      findsNothing,
    );
    expect(find.text('School uniform set'), findsOneWidget);
    expect(find.text('Science textbook · Grade 8'), findsNothing);
    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(searchField).controller!.text, isEmpty);
    expect(find.text('Science textbook · Grade 8'), findsOneWidget);

    await tester.tap(find.text('Textbooks'));
    await tester.pumpAndSettle();
    expect(find.text('School uniform set'), findsNothing);
    expect(find.text('Science textbook · Grade 8'), findsOneWidget);

    await tester.enterText(searchField, 'Grade 8');
    await tester.pumpAndSettle();
    expect(find.text('Science textbook · Grade 8'), findsNWidgets(2));
    expect(
      find.byKey(const ValueKey('search-suggestion-science-textbook-grade-8')),
      findsOneWidget,
    );
    expect(find.text('English reader · Grade 6'), findsNothing);

    await tester.tap(find.text('All').first);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Save item').first);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Saved listings'));
    await tester.pumpAndSettle();
    expect(find.text('Your saved finds'), findsOneWidget);
    expect(find.text('School uniform set'), findsOneWidget);
  });

  testWidgets('marketplace filters and sorting narrow and order listings', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(MaterialApp(home: _createShelfPage()));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('marketplace-filters')));
    await tester.pumpAndSettle();

    Future<void> choose(String key, String option) async {
      final dropdown = find.byKey(ValueKey(key));
      await tester.ensureVisible(dropdown);
      await tester.tap(dropdown);
      await tester.pumpAndSettle();
      await tester.tap(find.text(option).last);
      await tester.pumpAndSettle();
    }

    await choose('filter-category', 'Textbooks');
    await choose('filter-school-class', 'Grade 8');
    await choose('filter-condition', 'Good');
    await choose('filter-offer', 'Exchange');
    await choose('filter-sort', 'Title A–Z');

    final cityField = find.byKey(const ValueKey('filter-city'));
    await tester.ensureVisible(cityField);
    await tester.enterText(cityField, 'pUnE');
    await tester.ensureVisible(
      find.byKey(const ValueKey('apply-marketplace-filters')),
    );
    await tester.tap(find.byKey(const ValueKey('apply-marketplace-filters')));
    await tester.pumpAndSettle();

    expect(find.text('Sorted results'), findsOneWidget);
    expect(find.text('Science textbook · Grade 8'), findsOneWidget);
    expect(find.text('English reader · Grade 6'), findsNothing);
    expect(find.text('School uniform set'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('marketplace-filters')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('clear-marketplace-filters')));
    await tester.tap(find.byKey(const ValueKey('apply-marketplace-filters')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('marketplace-filters')));
    await tester.pumpAndSettle();
    await choose('filter-category', 'Uniforms');
    await choose('filter-uniform-size', 'M');
    await tester.tap(find.byKey(const ValueKey('apply-marketplace-filters')));
    await tester.pumpAndSettle();

    expect(find.text('School uniform set'), findsOneWidget);
    expect(find.text('Navy school sweater'), findsNothing);
  });

  testWidgets('notification center shows activity and marks it as read', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(MaterialApp(home: _createShelfPage()));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('notification-unread-badge')),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('open-notification-center')));
    await tester.pumpAndSettle();
    expect(find.text('Notifications'), findsOneWidget);
    expect(find.text('New request'), findsNWidgets(2));
    expect(find.text('Approval'), findsNWidgets(2));
    expect(find.text('Rejection'), findsNWidgets(2));
    expect(find.text('Message'), findsNWidgets(2));
    expect(find.text('3 unread notifications'), findsOneWidget);

    await tester.tap(
      find.byKey(const ValueKey('mark-notification-read-sample-request')),
    );
    await tester.pumpAndSettle();
    expect(find.text('2 unread notifications'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('unread-indicator-sample-request')),
      findsNothing,
    );

    await tester.tap(find.byKey(const ValueKey('mark-all-notifications-read')));
    await tester.pumpAndSettle();
    expect(find.text('You’re all caught up.'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('notification-filter-unread')));
    await tester.pumpAndSettle();
    expect(find.text('No unread notifications.'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('notification-center-back')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('notification-unread-badge')),
      findsNothing,
    );
  });

  testWidgets(
    'product details image, save, donation, and exchange requests work',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(MaterialApp(home: _createShelfPage()));
      await tester.pumpAndSettle();
      await tester.tap(find.text('School uniform set').first);
      await tester.pumpAndSettle();

      expect(find.byType(ListingDetailPage), findsOneWidget);
      expect(
        find.byKey(const ValueKey('listing-image-gallery')),
        findsOneWidget,
      );
      expect(find.text('Representative item photo'), findsOneWidget);
      expect(find.text('Offered by'), findsOneWidget);
      expect(find.text('Ananya'), findsOneWidget);
      expect(
        find.text(
          'Clean, gently used uniform set. Includes two shirts and one pair of trousers.',
        ),
        findsOneWidget,
      );

      final listingImage = tester.widget<Image>(
        find.descendant(
          of: find.byKey(const ValueKey('listing-image-gallery')),
          matching: find.byType(Image),
        ),
      );
      expect(
        (listingImage.image as AssetImage).assetName,
        'assets/listings/uniform-set.jpg',
      );

      await tester.tap(find.byTooltip('Save item'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Remove saved item'), findsOneWidget);
      await tester.tap(find.text('Request this donation'));
      await tester.pumpAndSettle();
      expect(find.text('Request a donation'), findsOneWidget);
      final submitRequest = find.byKey(
        const ValueKey('submit-marketplace-request'),
      );
      await tester.ensureVisible(submitRequest);
      await tester.tap(submitRequest);
      await tester.pumpAndSettle();
      expect(find.text('Enter your name.'), findsOneWidget);
      expect(find.text('Enter a valid email address.'), findsOneWidget);
      expect(find.text('Enter a valid phone number.'), findsOneWidget);
      expect(find.text('Enter your city.'), findsOneWidget);

      await tester.enterText(
        find.byKey(const ValueKey('requester-name')),
        'Nila Student',
      );
      await tester.enterText(
        find.byKey(const ValueKey('requester-email')),
        'nila@example.com',
      );
      await tester.enterText(
        find.byKey(const ValueKey('requester-phone')),
        '+91 9876543210',
      );
      await tester.enterText(
        find.byKey(const ValueKey('requester-city')),
        'Pune',
      );
      await tester.ensureVisible(submitRequest);
      await tester.tap(submitRequest);
      await tester.pumpAndSettle();
      expect(find.text('Donation request sent!'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('view-my-requests')));
      await tester.pumpAndSettle();
      expect(find.text('My Requests'), findsOneWidget);
      expect(find.textContaining('Saved on device'), findsOneWidget);
      expect(find.text('Requested by Nila Student'), findsOneWidget);

      await tester.tap(find.text('Explore').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Science textbook · Grade 8').first);
      await tester.pumpAndSettle();
      expect(find.text('Request an exchange'), findsOneWidget);
      await tester.tap(find.text('Request an exchange'));
      await tester.pumpAndSettle();
      expect(find.text('Share what you can offer.'), findsOneWidget);
      await tester.enterText(
        find.byKey(const ValueKey('request-offered-title')),
        'Maths textbook',
      );
      await tester.enterText(
        find.byKey(const ValueKey('request-offered-details')),
        'Grade 8 edition in very good condition.',
      );
      await tester.enterText(
        find.byKey(const ValueKey('requester-name')),
        'Ravi Reader',
      );
      await tester.enterText(
        find.byKey(const ValueKey('requester-email')),
        'ravi@example.com',
      );
      await tester.enterText(
        find.byKey(const ValueKey('requester-phone')),
        '+91 9876543211',
      );
      await tester.enterText(
        find.byKey(const ValueKey('requester-city')),
        'Pune',
      );
      await tester.ensureVisible(
        find.byKey(const ValueKey('submit-marketplace-request')),
      );
      await tester.tap(
        find.byKey(const ValueKey('submit-marketplace-request')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Exchange request sent!'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('view-my-requests')));
      await tester.pumpAndSettle();
      expect(find.text('Science textbook · Grade 8'), findsOneWidget);
      expect(find.textContaining('Saved on device'), findsNWidgets(2));
      expect(find.text('Offering: Maths textbook'), findsOneWidget);
    },
  );

  testWidgets('all five navigation destinations open their screens', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(MaterialApp(home: _createShelfPage()));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull, reason: 'home screen layout');
    expect(find.text('Find your next good thing'), findsOneWidget);

    await tester.tap(find.text('Explore').last);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull, reason: 'explore screen layout');
    expect(find.text('Explore community listings'), findsOneWidget);

    await tester.tap(find.text('Add Item').last);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull, reason: 'add-item screen layout');
    expect(find.text('Give a good thing a new home.'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const ValueKey('publish-listing')));
    await tester.tap(find.byKey(const ValueKey('publish-listing')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull, reason: 'listing form validation');
    expect(find.text('Add a short title for your listing.'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('listing-title')),
      'Grade 7 maths book',
    );
    await tester.enterText(
      find.byKey(const ValueKey('listing-description')),
      'Gently used textbook with all pages in great condition.',
    );
    await tester.enterText(find.byKey(const ValueKey('listing-city')), 'Pune');
    await tester.ensureVisible(find.byKey(const ValueKey('publish-listing')));
    await tester.tap(find.byKey(const ValueKey('publish-listing')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull, reason: 'listing creation');
    expect(find.text('Find your next good thing'), findsOneWidget);
    expect(find.text('Grade 7 maths book'), findsOneWidget);

    await tester.ensureVisible(find.text('Grade 7 maths book'));
    await tester.tap(find.text('Grade 7 maths book'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Request this donation'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('requester-name')),
      'Test Requester',
    );
    await tester.enterText(
      find.byKey(const ValueKey('requester-email')),
      'requester@example.com',
    );
    await tester.enterText(
      find.byKey(const ValueKey('requester-phone')),
      '9876543210',
    );
    await tester.enterText(
      find.byKey(const ValueKey('requester-city')),
      'Pune',
    );
    await tester.ensureVisible(
      find.byKey(const ValueKey('submit-marketplace-request')),
    );
    await tester.tap(find.byKey(const ValueKey('submit-marketplace-request')));
    await tester.pumpAndSettle();
    expect(find.text('Donation request sent!'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('view-my-requests')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull, reason: 'request screen layout');
    expect(find.text('Grade 7 maths book'), findsOneWidget);
    expect(find.textContaining('Saved on device'), findsOneWidget);

    await tester.tap(find.text('Explore').last);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull, reason: 'return to explore');
    expect(find.text('Explore community listings'), findsOneWidget);

    await tester.tap(find.text('Profile').last);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull, reason: 'profile screen layout');
    expect(find.text('Your ShelfLoop profile'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('open-my-products')));
    await tester.pumpAndSettle();
    expect(find.text('My products'), findsOneWidget);
    expect(find.text('Pending'), findsOneWidget);
    expect(find.text('Approved 0'), findsOneWidget);
    expect(find.text('Rejected 0'), findsOneWidget);

    final availabilitySwitch = find.byType(Switch).first;
    await tester.ensureVisible(availabilitySwitch);
    await tester.tap(availabilitySwitch);
    await tester.pumpAndSettle();
    expect(find.text('Unavailable'), findsOneWidget);

    await tester.tap(find.byTooltip('Edit Grade 7 maths book'));
    await tester.pumpAndSettle();
    final titleField = find.byKey(const ValueKey('listing-title'));
    await tester.ensureVisible(titleField);
    await tester.enterText(titleField, 'Updated maths textbook');
    await tester.ensureVisible(find.byKey(const ValueKey('publish-listing')));
    await tester.tap(find.byKey(const ValueKey('publish-listing')));
    await tester.pumpAndSettle();
    expect(find.text('Updated maths textbook'), findsOneWidget);
    expect(find.text('Unavailable'), findsOneWidget);

    await tester.ensureVisible(find.byTooltip('Delete Updated maths textbook'));
    await tester.tap(find.byTooltip('Delete Updated maths textbook'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('No products uploaded yet.'), findsOneWidget);
  });
}

ShelfLoopApp _createApp() {
  return ShelfLoopApp(getMarketplaceListings: _createGetMarketplaceListings());
}

ShelfPage _createShelfPage() {
  return ShelfPage(getMarketplaceListings: _createGetMarketplaceListings());
}

GetMarketplaceListings _createGetMarketplaceListings() {
  return GetMarketplaceListings(
    MarketplaceRepositoryImpl(SampleMarketplaceDataSource()),
  );
}
