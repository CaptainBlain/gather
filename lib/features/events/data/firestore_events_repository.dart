import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/event.dart';
import 'event_firestore_mapper.dart';
import 'events_repository.dart';

/// Reads events from the `events` collection in Cloud Firestore.
class FirestoreEventsRepository implements EventsRepository {
  FirestoreEventsRepository(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Event> get _events => _firestore
      .collection('events')
      .withConverter<Event>(
        fromFirestore: (snapshot, _) =>
            EventFirestoreMapper.fromFirestore(snapshot.id, snapshot.data()!),
        toFirestore: (event, _) => EventFirestoreMapper.toFirestore(event),
      );

  @override
  Stream<List<Event>> watchEvents() => _events
      .orderBy('startsAt')
      .snapshots()
      .map((snapshot) => [for (final doc in snapshot.docs) doc.data()]);

  @override
  Stream<Event?> watchEvent(String id) =>
      _events.doc(id).snapshots().map((snapshot) => snapshot.data());
}
