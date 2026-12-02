import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/misc.dart';

import '../../features/bookings/application/bookings_providers.dart';
import '../../features/bookings/data/firestore_bookings_repository.dart';
import '../../features/events/application/events_providers.dart';
import '../../features/events/data/firestore_events_repository.dart';
import '../../features/profile/application/profile_providers.dart';
import '../../features/profile/data/firebase_account_repository.dart';
import 'firebase_config.dart';

/// Starts Firebase, signs the member in anonymously and returns the overrides
/// that point the app at Cloud Firestore.
Future<List<Override>> firebaseOverrides() async {
  await Firebase.initializeApp(options: FirebaseConfig.currentPlatform);
  final firestore = FirebaseFirestore.instance;
  final auth = FirebaseAuth.instance;

  if (FirebaseConfig.useEmulator) {
    // Ports match firebase.json.
    firestore.useFirestoreEmulator(FirebaseConfig.emulatorHost, 8085);
    await auth.useAuthEmulator(FirebaseConfig.emulatorHost, 9199);
  }

  // On the web the saved session is restored asynchronously, so currentUser
  // can still be null here. Waiting for the first auth state keeps a
  // returning visitor on the same anonymous user, and their bookings.
  final user = auth.currentUser ?? await auth.authStateChanges().first;
  if (user == null) {
    try {
      await auth.signInAnonymously();
    } on FirebaseAuthException catch (error) {
      // Without a user the security rules refuse every read, so the app
      // shows its error states. Usually this means the Anonymous provider
      // is not enabled in the Firebase console.
      debugPrint('Anonymous sign in failed: ${error.code}. ${error.message}');
    }
  }

  return [
    eventsRepositoryProvider.overrideWithValue(
      FirestoreEventsRepository(firestore),
    ),
    bookingsRepositoryProvider.overrideWithValue(
      FirestoreBookingsRepository(firestore: firestore, auth: auth),
    ),
    accountRepositoryProvider.overrideWithValue(
      FirebaseAccountRepository(auth),
    ),
  ];
}
