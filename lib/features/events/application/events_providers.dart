import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';

import '../../../core/providers/clock_provider.dart';
import '../data/events_repository.dart';
import '../domain/event.dart';
import '../domain/event_category.dart';

/// Provided at start up (see `main.dart`) and overridden in tests.
final eventsRepositoryProvider = Provider<EventsRepository>(
  (ref) =>
      throw UnimplementedError('eventsRepositoryProvider must be overridden'),
);

/// Every event, past and future, ordered by start time.
final eventsProvider = StreamProvider<List<Event>>(
  (ref) => ref.watch(eventsRepositoryProvider).watchEvents(),
);

/// A single event by id, read straight from [eventsProvider] so it is
/// available immediately when opened from a list. Holds `null` if there is
/// no match.
///
/// This is a `select` rather than a provider family so screens that sit
/// underneath another route stay in step without scheduling their own
/// rebuilds (see `GatherApp`).
ProviderListenable<AsyncValue<Event?>> eventProvider(String id) =>
    eventsProvider.select(
      (events) => events.whenData((list) {
        for (final event in list) {
          if (event.id == id) return event;
        }
        return null;
      }),
    );

/// Events that have not finished yet.
final upcomingEventsProvider = Provider<AsyncValue<List<Event>>>((ref) {
  final now = ref.watch(clockProvider)();
  return ref
      .watch(eventsProvider)
      .whenData(
        (events) => events.where((event) => !event.hasEndedAt(now)).toList(),
      );
});

/// Upcoming events picked out for the Discover carousel.
final featuredEventsProvider = Provider<AsyncValue<List<Event>>>((ref) {
  return ref
      .watch(upcomingEventsProvider)
      .whenData((events) => events.where((event) => event.featured).toList());
});

/// Search text and category chosen on the Discover screen.
class DiscoverFilter {
  const DiscoverFilter({this.query = '', this.category});

  final String query;

  /// `null` means all categories.
  final EventCategory? category;

  bool get isActive => query.trim().isNotEmpty || category != null;

  bool matches(Event event) {
    if (category != null && event.category != category) return false;
    final needle = query.trim().toLowerCase();
    if (needle.isEmpty) return true;
    return [
      event.title,
      event.venueName,
      event.city,
      event.category.label,
      event.hostName,
    ].any((field) => field.toLowerCase().contains(needle));
  }

  @override
  bool operator ==(Object other) =>
      other is DiscoverFilter &&
      other.query == query &&
      other.category == category;

  @override
  int get hashCode => Object.hash(query, category);
}

final discoverFilterProvider =
    NotifierProvider<DiscoverFilterController, DiscoverFilter>(
      DiscoverFilterController.new,
    );

class DiscoverFilterController extends Notifier<DiscoverFilter> {
  @override
  DiscoverFilter build() => const DiscoverFilter();

  void setQuery(String query) =>
      state = DiscoverFilter(query: query, category: state.category);

  /// Selecting the active category again clears it.
  void toggleCategory(EventCategory? category) => state = DiscoverFilter(
    query: state.query,
    category: state.category == category ? null : category,
  );

  void clear() => state = const DiscoverFilter();
}

/// Upcoming events that match the current Discover filter.
final filteredEventsProvider = Provider<AsyncValue<List<Event>>>((ref) {
  final filter = ref.watch(discoverFilterProvider);
  return ref
      .watch(upcomingEventsProvider)
      .whenData((events) => events.where(filter.matches).toList());
});
