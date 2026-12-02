import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/routing/routes.dart';
import '../../../core/theme/theme_context.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/fade_slide_in.dart';
import '../../../core/widgets/skeleton.dart';
import '../application/bookings_providers.dart';
import 'widgets/booking_ticket.dart';

class BookingsScreen extends ConsumerWidget {
  const BookingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final upcoming = ref.watch(upcomingBookingsProvider);
    final past = ref.watch(pastBookingsProvider);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  Insets.xl,
                  Insets.lg,
                  Insets.xl,
                  Insets.lg,
                ),
                child: Semantics(
                  header: true,
                  child: Text(
                    'Your bookings',
                    style: context.text.displaySmall,
                  ),
                ),
              ),
              Padding(
                padding: Insets.screen,
                child: Container(
                  padding: const EdgeInsets.all(Insets.xs),
                  decoration: BoxDecoration(
                    color: context.colors.surfaceContainerHigh,
                    borderRadius: Radii.pillAll,
                  ),
                  child: TabBar(
                    tabs: [
                      Tab(text: _tabLabel('Upcoming', upcoming)),
                      Tab(text: _tabLabel('Past', past)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: Insets.md),
              Expanded(
                child: TabBarView(
                  children: [
                    _BookingList(
                      source: upcomingBookingsProvider,
                      emptyState: EmptyState(
                        icon: Icons.confirmation_number_outlined,
                        title: 'No plans yet',
                        message:
                            'Book a place at an event and your tickets will appear here.',
                        actionLabel: 'Discover events',
                        onAction: () => context.go(Routes.discover),
                      ),
                    ),
                    _BookingList(
                      source: pastBookingsProvider,
                      isPast: true,
                      emptyState: const EmptyState(
                        icon: Icons.history_rounded,
                        title: 'No past events',
                        message: 'Events you have been to will show up here.',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _tabLabel(String label, AsyncValue<List<BookedEvent>> items) {
    final count = items.value?.length ?? 0;
    return count == 0 ? label : '$label ($count)';
  }
}

class _BookingList extends ConsumerWidget {
  const _BookingList({
    required this.source,
    required this.emptyState,
    this.isPast = false,
  });

  final ProviderListenable<AsyncValue<List<BookedEvent>>> source;
  final Widget emptyState;
  final bool isPast;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(source);

    Future<void> refresh() async {
      ref.invalidate(bookingsProvider);
      await ref.read(bookingsProvider.future);
    }

    final Widget child = switch (value) {
      AsyncData(value: final list) when list.isEmpty => LayoutBuilder(
        key: const ValueKey('empty'),
        builder: (context, constraints) => SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Center(child: emptyState),
          ),
        ),
      ),
      AsyncData(value: final list) => ListView.separated(
        key: const ValueKey('list'),
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          Insets.xl,
          Insets.md,
          Insets.xl,
          Insets.xxl,
        ),
        // Upcoming bookings end with a prompt to find the next plan.
        itemCount: isPast ? list.length : list.length + 1,
        separatorBuilder: (_, _) => const SizedBox(height: Insets.lg),
        itemBuilder: (context, index) => FadeSlideIn(
          index: index,
          child: index < list.length
              ? BookingTicket(item: list[index], isPast: isPast)
              : const _NextPlanPrompt(),
        ),
      ),
      AsyncError() => const Center(
        key: ValueKey('error'),
        child: EmptyState(
          icon: Icons.cloud_off_rounded,
          title: 'Could not load bookings',
          message: 'Pull down to try again.',
        ),
      ),
      _ => ListView(
        key: const ValueKey('loading'),
        padding: const EdgeInsets.all(Insets.xl),
        children: const [
          Shimmer(child: EventCardSkeleton()),
          SizedBox(height: Insets.xl),
          Shimmer(child: EventCardSkeleton()),
        ],
      ),
    };

    return RefreshIndicator(
      onRefresh: refresh,
      child: AnimatedSwitcher(duration: Motion.medium, child: child),
    );
  }
}

class _NextPlanPrompt extends StatelessWidget {
  const _NextPlanPrompt();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.all(Insets.xl),
      decoration: BoxDecoration(
        color: colors.secondaryContainer,
        borderRadius: Radii.lgAll,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Find your next plan',
                  style: context.text.headlineSmall?.copyWith(
                    color: colors.onSecondaryContainer,
                  ),
                ),
                const SizedBox(height: Insets.xs),
                Text(
                  'New run clubs, suppers and classes are added every week.',
                  style: context.text.bodyMedium?.copyWith(
                    color: colors.onSecondaryContainer,
                  ),
                ),
                const SizedBox(height: Insets.lg),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: colors.secondary,
                    foregroundColor: colors.onSecondary,
                  ),
                  onPressed: () => context.go(Routes.discover),
                  child: const Text('Discover events'),
                ),
              ],
            ),
          ),
          const SizedBox(width: Insets.lg),
          Icon(
            Icons.explore_rounded,
            size: Sizes.avatarLg,
            color: colors.onSecondaryContainer.withValues(
              alpha: Opacities.subtle,
            ),
          ),
        ],
      ),
    );
  }
}
