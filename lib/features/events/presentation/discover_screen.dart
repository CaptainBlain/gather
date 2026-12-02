import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/clock_provider.dart';
import '../../../core/theme/theme_context.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/fade_slide_in.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/skeleton.dart';
import '../../profile/application/profile_providers.dart';
import '../application/events_providers.dart';
import '../domain/event.dart';
import 'widgets/category_filter_bar.dart';
import 'widgets/event_card.dart';
import 'widgets/featured_carousel.dart';

class DiscoverScreen extends ConsumerStatefulWidget {
  const DiscoverScreen({super.key});

  @override
  ConsumerState<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends ConsumerState<DiscoverScreen> {
  final _search = TextEditingController();

  @override
  void initState() {
    super.initState();
    _search.text = ref.read(discoverFilterProvider).query;
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    ref.invalidate(eventsProvider);
    await ref.read(eventsProvider.future);
  }

  void _clearFilters() {
    _search.clear();
    ref.read(discoverFilterProvider.notifier).clear();
  }

  @override
  Widget build(BuildContext context) {
    final filter = ref.watch(discoverFilterProvider);
    final results = ref.watch(filteredEventsProvider);
    final featured = ref.watch(featuredEventsProvider).value ?? const <Event>[];
    final showFeatured = !filter.isActive && featured.isNotEmpty;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: _refresh,
          child: CustomScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            slivers: [
              const SliverToBoxAdapter(child: _Greeting()),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    Insets.xl,
                    Insets.lg,
                    Insets.xl,
                    Insets.md,
                  ),
                  child: _SearchField(
                    controller: _search,
                    onChanged: ref
                        .read(discoverFilterProvider.notifier)
                        .setQuery,
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: CategoryFilterBar(
                  selected: filter.category,
                  onSelected: ref
                      .read(discoverFilterProvider.notifier)
                      .toggleCategory,
                ),
              ),
              SliverToBoxAdapter(
                child: AnimatedSize(
                  duration: Motion.medium,
                  curve: Motion.standard,
                  alignment: Alignment.topCenter,
                  child: AnimatedSwitcher(
                    duration: Motion.medium,
                    child: showFeatured
                        ? Column(
                            key: const ValueKey('featured'),
                            children: [
                              const SectionHeader(title: 'Featured this week'),
                              FeaturedCarousel(events: featured),
                            ],
                          )
                        : const SizedBox(
                            key: ValueKey('no-featured'),
                            width: double.infinity,
                          ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: SectionHeader(
                  title: filter.isActive ? 'Results' : 'Coming up',
                  trailing: results.whenOrNull(
                    data: (events) => Text(
                      events.length == 1
                          ? '1 event'
                          : '${events.length} events',
                      style: context.text.labelLarge?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              ),
              ...switch (results) {
                AsyncData(value: final events) when events.isEmpty => [
                  SliverToBoxAdapter(
                    child: EmptyState(
                      icon: Icons.search_off_rounded,
                      title: 'Nothing matches yet',
                      message:
                          'Try a different search or category. New events are added every week.',
                      actionLabel: 'Clear filters',
                      onAction: _clearFilters,
                    ),
                  ),
                ],
                AsyncData(value: final events) => [
                  SliverPadding(
                    padding: Insets.screen,
                    sliver: SliverList.separated(
                      itemCount: events.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: Insets.md),
                      itemBuilder: (context, index) => FadeSlideIn(
                        key: ValueKey('${filter.hashCode}-${events[index].id}'),
                        index: index,
                        child: EventCard(event: events[index]),
                      ),
                    ),
                  ),
                ],
                AsyncError() => [
                  SliverToBoxAdapter(
                    child: EmptyState(
                      icon: Icons.cloud_off_rounded,
                      title: 'Could not load events',
                      message: 'Check your connection and try again.',
                      actionLabel: 'Try again',
                      onAction: () => ref.invalidate(eventsProvider),
                    ),
                  ),
                ],
                _ => [
                  SliverPadding(
                    padding: Insets.screen,
                    sliver: SliverList.separated(
                      itemCount: 4,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: Insets.lg),
                      itemBuilder: (_, _) =>
                          const Shimmer(child: EventCardSkeleton()),
                    ),
                  ),
                ],
              },
              const SliverToBoxAdapter(child: SizedBox(height: Insets.xxl)),
            ],
          ),
        ),
      ),
    );
  }
}

class _Greeting extends ConsumerWidget {
  const _Greeting();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final member = ref.watch(memberProvider);
    final hour = ref.watch(clockProvider)().hour;
    final greeting = hour < 12
        ? 'Good morning'
        : hour < 18
        ? 'Good afternoon'
        : 'Good evening';
    final firstName = member.name.split(' ').first;

    return Padding(
      padding: const EdgeInsets.fromLTRB(Insets.xl, Insets.lg, Insets.xl, 0),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$greeting, $firstName',
                  style: context.text.titleSmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: Insets.xs),
                Semantics(
                  header: true,
                  child: Text(
                    'Find your people',
                    style: context.text.displaySmall,
                  ),
                ),
              ],
            ),
          ),
          CircleAvatar(
            radius: Sizes.avatar / 2,
            backgroundColor: context.colors.primaryContainer,
            child: Text(
              member.initials,
              style: context.text.titleMedium?.copyWith(
                color: context.colors.onPrimaryContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({required this.controller, required this.onChanged});

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: controller,
      builder: (context, value, _) => TextField(
        controller: controller,
        onChanged: onChanged,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: 'Search events, venues or cities',
          prefixIcon: const Icon(Icons.search_rounded),
          suffixIcon: value.text.isEmpty
              ? null
              : IconButton(
                  tooltip: 'Clear search',
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () {
                    controller.clear();
                    onChanged('');
                  },
                ),
        ),
      ),
    );
  }
}
