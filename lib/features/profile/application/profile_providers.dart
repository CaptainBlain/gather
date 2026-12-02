import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../events/domain/event_category.dart';
import '../data/account_repository.dart';
import '../domain/account.dart';
import '../domain/member.dart';

/// In memory by default; the Firebase backend overrides it.
final accountRepositoryProvider = Provider<AccountRepository>((ref) {
  final repository = InMemoryAccountRepository();
  ref.onDispose(repository.dispose);
  return repository;
});

final accountProvider = StreamProvider<Account>(
  (ref) => ref.watch(accountRepositoryProvider).watchAccount(),
);

/// Demo member until Firebase Auth is wired up.
final memberProvider = Provider<Member>(
  (ref) => Member(
    name: 'Alex Morgan',
    homeCity: 'Bristol',
    memberSince: DateTime(2025, 3),
  ),
);

/// Categories the member wants to see more of.
final interestsProvider =
    NotifierProvider<InterestsController, Set<EventCategory>>(
      InterestsController.new,
    );

class InterestsController extends Notifier<Set<EventCategory>> {
  @override
  Set<EventCategory> build() => {
    EventCategory.runClub,
    EventCategory.supperClub,
    EventCategory.climbing,
  };

  void toggle(EventCategory category) => state = state.contains(category)
      ? ({...state}..remove(category))
      : {...state, category};
}

final notificationsEnabledProvider =
    NotifierProvider<NotificationsController, bool>(
      NotificationsController.new,
    );

class NotificationsController extends Notifier<bool> {
  @override
  bool build() => true;

  void set({required bool enabled}) => state = enabled;
}

/// The app wide theme mode, changed from the Profile settings.
final themeModeProvider = NotifierProvider<ThemeModeController, ThemeMode>(
  ThemeModeController.new,
);

class ThemeModeController extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => ThemeMode.system;

  void set(ThemeMode mode) => state = mode;
}
