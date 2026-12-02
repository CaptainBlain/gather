import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/event.dart';
import '../domain/event_category.dart';

/// Converts between [Event] and its Firestore document in `events/{id}`.
///
/// Kept free of any Firebase app instance so it can be unit tested.
abstract final class EventFirestoreMapper {
  static Event fromFirestore(String id, Map<String, Object?> data) {
    final location = data['location']! as GeoPoint;
    return Event(
      id: id,
      title: data['title']! as String,
      category: EventCategory.fromKey(data['category']! as String),
      summary: data['summary']! as String,
      description: data['description']! as String,
      hostName: data['hostName']! as String,
      hostBio: data['hostBio']! as String,
      venueName: data['venueName']! as String,
      address: data['address']! as String,
      city: data['city']! as String,
      latitude: location.latitude,
      longitude: location.longitude,
      startsAt: (data['startsAt']! as Timestamp).toDate(),
      duration: Duration(minutes: data['durationMinutes']! as int),
      pricePence: data['pricePence']! as int,
      capacity: data['capacity']! as int,
      spotsTaken: data['spotsTaken']! as int,
      featured: data['featured'] as bool? ?? false,
    );
  }

  static Map<String, Object?> toFirestore(Event event) => {
    'title': event.title,
    'category': event.category.key,
    'summary': event.summary,
    'description': event.description,
    'hostName': event.hostName,
    'hostBio': event.hostBio,
    'venueName': event.venueName,
    'address': event.address,
    'city': event.city,
    'location': GeoPoint(event.latitude, event.longitude),
    'startsAt': Timestamp.fromDate(event.startsAt),
    'durationMinutes': event.duration.inMinutes,
    'pricePence': event.pricePence,
    'capacity': event.capacity,
    'spotsTaken': event.spotsTaken,
    'featured': event.featured,
  };
}
