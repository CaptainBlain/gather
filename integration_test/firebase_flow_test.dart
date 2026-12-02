// End to end check of the Firebase backend: anonymous sign in, reading
// events, booking places in a transaction under the security rules, and
// turning the guest into an email account.
//
// Run it against the local emulators (seeded with `npm run seed -- --emulator`
// in firestore/):
//
//   flutter test integration_test/firebase_flow_test.dart -d <device> \
//     --dart-define-from-file=config/firebase.emulator.json
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gather/app.dart';
import 'package:gather/bootstrap.dart';
import 'package:gather/features/bookings/presentation/widgets/booking_ticket.dart';
import 'package:gather/features/events/presentation/widgets/event_card.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<void> settle(WidgetTester tester, [int seconds = 0]) async {
    await tester.pumpAndSettle();
    if (seconds > 0) {
      await Future<void>.delayed(Duration(seconds: seconds));
      await tester.pumpAndSettle();
    }
  }

  testWidgets(
    'a guest books places and then creates an account',
    skip: Backend.selected != Backend.firebase,
    (tester) async {
      final overrides = await appOverrides(bundle: rootBundle);
      final uid = FirebaseAuth.instance.currentUser?.uid;
      expect(uid, isNotNull, reason: 'anonymous sign in should succeed');

      await tester.pumpWidget(
        ProviderScope(
          overrides: overrides,
          child: const GatherApp(useGoogleFonts: false),
        ),
      );
      await settle(tester, 2);

      // Events come from Firestore.
      expect(find.byType(EventCard), findsWidgets);

      // Book two places on the first event in the list.
      await tester.ensureVisible(find.byType(EventCard).first);
      await settle(tester);
      await tester.tap(find.byType(EventCard).first);
      await settle(tester);
      await tester.tap(find.widgetWithText(FilledButton, 'Book a place'));
      await settle(tester);
      await tester.tap(find.byTooltip('Add a ticket'));
      await settle(tester);
      await tester.tap(find.widgetWithText(FilledButton, 'Continue'));
      await settle(tester);
      await tester.tap(
        find.descendant(
          of: find.byType(FilledButton),
          matching: find.textContaining(RegExp('Pay|Confirm')),
        ),
      );
      await settle(tester, 3);
      expect(find.text("You're going"), findsOneWidget);

      // The booking is read back from Firestore for this user.
      await tester.tap(find.text('View my bookings'));
      await settle(tester, 2);
      expect(find.byType(BookingTicket), findsOneWidget);

      // Turn the guest into an email account; the user id must not change.
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('Profile'),
        ),
      );
      await settle(tester);
      await tester.tap(find.widgetWithText(FilledButton, 'Create an account'));
      await settle(tester);
      final email = 'guest${DateTime.now().millisecondsSinceEpoch}@example.com';
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Email'),
        email,
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Password'),
        'long-enough-password',
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Create account'));
      await settle(tester, 2);

      expect(find.text(email), findsOneWidget);
      expect(FirebaseAuth.instance.currentUser?.uid, uid);
      expect(FirebaseAuth.instance.currentUser?.isAnonymous, isFalse);

      // Bookings carried over.
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('Bookings'),
        ),
      );
      await settle(tester, 1);
      expect(find.byType(BookingTicket), findsOneWidget);
    },
  );
}
