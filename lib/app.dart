import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';

import 'core/routing/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/bookings/application/bookings_providers.dart';
import 'features/events/application/events_providers.dart';
import 'features/profile/application/profile_providers.dart';

class GatherApp extends ConsumerWidget {
  const GatherApp({this.useGoogleFonts = true, super.key});

  /// Tests switch this off so fonts are never fetched over the network.
  final bool useGoogleFonts;

  static final _sharedState = <ProviderListenable<Object?>>[
    filteredEventsProvider,
    featuredEventsProvider,
    upcomingBookingsProvider,
    pastBookingsProvider,
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Screens pause their provider subscriptions while another route covers
    // them. Listening to the shared derived providers here, above the
    // Navigator, keeps them current so nothing is stale when a screen
    // resumes mid build.
    for (final provider in _sharedState) {
      ref.listen(provider, (_, _) {});
    }

    final router = ref.watch(routerProvider);
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp.router(
      title: 'Gather',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(useGoogleFonts: useGoogleFonts),
      darkTheme: AppTheme.dark(useGoogleFonts: useGoogleFonts),
      themeMode: themeMode,
      routerConfig: router,
    );
  }
}
