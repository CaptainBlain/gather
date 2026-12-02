import 'package:gather/features/bookings/domain/booking.dart';
import 'package:gather/features/events/domain/event.dart';
import 'package:gather/features/events/domain/event_category.dart';

/// "Now" for every test, so date logic is deterministic.
final testNow = DateTime(2026, 6, 1, 9);

Event buildEvent({
  String id = 'evt-1',
  String title = 'Test event',
  EventCategory category = EventCategory.runClub,
  String city = 'London',
  String venueName = 'Test venue',
  int startsInDays = 3,
  int pricePence = 1200,
  int capacity = 20,
  int spotsTaken = 5,
  bool featured = false,
}) {
  final (latitude, longitude) = _cityCentres[city] ?? (51.5, -0.1);
  return Event(
    id: id,
    title: title,
    category: category,
    summary: 'A short summary.',
    description: 'A longer description of the event.',
    hostName: 'Sam Host',
    hostBio: 'Hosts lovely events.',
    venueName: venueName,
    address: '1 Test Street, $city',
    city: city,
    latitude: latitude,
    longitude: longitude,
    startsAt: testNow.add(Duration(days: startsInDays, hours: 10)),
    duration: const Duration(hours: 2),
    pricePence: pricePence,
    capacity: capacity,
    spotsTaken: spotsTaken,
    featured: featured,
  );
}

const _cityCentres = {
  'London': (51.507, -0.128),
  'Manchester': (53.481, -2.243),
  'Bristol': (51.455, -2.588),
  'Birmingham': (52.486, -1.890),
};

/// A small, varied set of events used by the widget tests.
List<Event> sampleEvents() => [
  buildEvent(
    id: 'evt-run',
    title: 'Morning canal run',
    startsInDays: 1,
    pricePence: 0,
    featured: true,
  ),
  buildEvent(
    id: 'evt-climb',
    title: 'Bouldering social',
    category: EventCategory.climbing,
    city: 'Manchester',
    startsInDays: 2,
    pricePence: 1400,
    featured: true,
  ),
  buildEvent(
    id: 'evt-supper',
    title: 'Harvest supper',
    category: EventCategory.supperClub,
    city: 'Bristol',
    startsInDays: 4,
    pricePence: 3800,
    capacity: 10,
    spotsTaken: 10,
  ),
  buildEvent(
    id: 'evt-past',
    title: 'Summer picnic',
    category: EventCategory.family,
    startsInDays: -5,
    pricePence: 500,
  ),
];

Booking buildBooking({
  String id = 'GTH-0001',
  String eventId = 'evt-past',
  int quantity = 2,
  int totalPence = 1000,
}) => Booking(
  id: id,
  eventId: eventId,
  quantity: quantity,
  totalPence: totalPence,
  paymentReference: 'test_pay_0001',
  createdAt: testNow.subtract(const Duration(days: 10)),
);
