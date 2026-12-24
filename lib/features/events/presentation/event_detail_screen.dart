import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/clock_provider.dart';
import '../../../core/routing/routes.dart';
import '../../../core/theme/theme_context.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/event_artwork.dart';
import '../../../core/widgets/pills.dart';
import '../../bookings/application/bookings_providers.dart';
import '../application/events_providers.dart';
import '../domain/event.dart';
import 'widgets/event_card.dart';

class EventDetailScreen extends ConsumerWidget {
  const EventDetailScreen({required this.eventId, this.heroTag, super.key});

  final String eventId;

  /// Matches the Hero on the card that opened this page.
  final String? heroTag;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return switch (ref.watch(eventProvider(eventId))) {
      AsyncData(value: final event?) => _EventDetailView(
        event: event,
        heroTag: heroTag ?? eventHeroTag('detail', event.id),
      ),
      AsyncData() || AsyncError() => Scaffold(
        appBar: AppBar(),
        body: Center(
          child: EmptyState(
            icon: Icons.event_busy_rounded,
            title: 'Event not found',
            message: 'This event may have been cancelled or removed.',
            actionLabel: 'Browse events',
            onAction: () => context.go(Routes.discover),
          ),
        ),
      ),
      _ => const Scaffold(body: Center(child: CircularProgressIndicator())),
    };
  }
}

class _EventDetailView extends ConsumerStatefulWidget {
  const _EventDetailView({required this.event, required this.heroTag});

  final Event event;
  final String heroTag;

  @override
  ConsumerState<_EventDetailView> createState() => _EventDetailViewState();
}

class _EventDetailViewState extends ConsumerState<_EventDetailView> {
  final _scroll = ScrollController();
  bool _collapsed = false;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
  }

  void _onScroll() {
    final collapsed = _scroll.offset > Sizes.heroHeight - kToolbarHeight * 2;
    if (collapsed != _collapsed) setState(() => _collapsed = collapsed);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final event = widget.event;
    final tickets = ref.watch(ticketsForEventProvider(event.id));
    final colors = context.colors;

    return Scaffold(
      body: CustomScrollView(
        controller: _scroll,
        slivers: [
          SliverAppBar(
            pinned: true,
            stretch: true,
            expandedHeight: Sizes.heroHeight,
            backgroundColor: colors.surface,
            leading: const Padding(
              padding: EdgeInsets.all(Insets.xs),
              child: _GlassBackButton(),
            ),
            title: AnimatedOpacity(
              opacity: _collapsed ? 1 : 0,
              duration: Motion.fast,
              child: Text(
                event.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Hero(
                tag: widget.heroTag,
                child: EventArtwork(
                  category: event.category,
                  seed: event.id,
                  layout: ArtworkLayout.hero,
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                Insets.xl,
                Insets.xl,
                Insets.xl,
                Insets.xxl,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: Insets.sm,
                    runSpacing: Insets.sm,
                    children: [
                      Pill(
                        label: event.category.label,
                        icon: event.category.icon,
                        background: colors.primaryContainer,
                        foreground: colors.onPrimaryContainer,
                      ),
                      Pill(
                        label: event.city,
                        icon: Icons.location_city_rounded,
                        background: colors.surfaceContainerHigh,
                        foreground: colors.onSurface,
                      ),
                    ],
                  ),
                  const SizedBox(height: Insets.md),
                  Semantics(
                    header: true,
                    child: Text(event.title, style: context.text.headlineLarge),
                  ),
                  const SizedBox(height: Insets.sm),
                  Text(
                    event.summary,
                    style: context.text.bodyLarge?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  AnimatedSwitcher(
                    duration: Motion.medium,
                    child: tickets > 0
                        ? Padding(
                            key: const ValueKey('booked'),
                            padding: const EdgeInsets.only(top: Insets.lg),
                            child: _BookedBanner(tickets: tickets),
                          )
                        : const SizedBox(
                            key: ValueKey('not-booked'),
                            width: double.infinity,
                          ),
                  ),
                  const SizedBox(height: Insets.xl),
                  _InfoPanel(event: event),
                  const SizedBox(height: Insets.xl),
                  Text('About this event', style: context.text.titleLarge),
                  const SizedBox(height: Insets.sm),
                  Text(event.description, style: context.text.bodyLarge),
                  const SizedBox(height: Insets.xl),
                  Text('Your host', style: context.text.titleLarge),
                  const SizedBox(height: Insets.md),
                  _HostCard(event: event),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _BookingBar(event: event),
    );
  }
}

class _GlassBackButton extends StatelessWidget {
  const _GlassBackButton();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: context.colors.surfaceContainerLowest.withValues(
          alpha: Opacities.high,
        ),
        boxShadow: context.palette.shadowSm,
      ),
      child: IconButton(
        tooltip: 'Back',
        icon: const Icon(Icons.arrow_back_rounded),
        // Opened from a link there is nothing underneath, so go to Discover.
        onPressed: () =>
            context.canPop() ? context.pop() : context.go(Routes.discover),
      ),
    );
  }
}

class _BookedBanner extends StatelessWidget {
  const _BookedBanner({required this.tickets});

  final int tickets;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.all(Insets.md),
      decoration: BoxDecoration(
        color: palette.successContainer,
        borderRadius: Radii.mdAll,
      ),
      child: Row(
        children: [
          Icon(Icons.check_circle_rounded, color: palette.onSuccessContainer),
          const SizedBox(width: Insets.md),
          Expanded(
            child: Text(
              "You're going. You have ${formatTickets(tickets)} for this event.",
              style: context.text.titleSmall?.copyWith(
                color: palette.onSuccessContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoPanel extends StatelessWidget {
  const _InfoPanel({required this.event});

  final Event event;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final low = SpotsPill.isLow(event) || event.isSoldOut;
    return Container(
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: Radii.lgAll,
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Column(
        children: [
          _InfoRow(
            icon: Icons.calendar_today_rounded,
            title: formatLongDay(event.startsAt),
            subtitle: formatTimeRange(event.startsAt, event.endsAt),
          ),
          const Divider(indent: Insets.lg, endIndent: Insets.lg),
          _InfoRow(
            icon: Icons.place_rounded,
            title: event.venueName,
            subtitle: event.address,
          ),
          const Divider(indent: Insets.lg, endIndent: Insets.lg),
          _InfoRow(
            icon: Icons.sell_rounded,
            title: event.isFree
                ? 'Free'
                : '${formatPrice(event.pricePence)} per person',
            subtitle: event.isFree
                ? 'No ticket fee'
                : 'Paid securely when you book',
          ),
          const Divider(indent: Insets.lg, endIndent: Insets.lg),
          _InfoRow(
            icon: Icons.groups_rounded,
            title: formatSpotsLeft(event.spotsLeft),
            subtitle: '${event.spotsTaken} of ${event.capacity} places booked',
            footer: Semantics(
              label: '${(event.fillRatio * 100).round()} percent booked',
              child: LinearProgressIndicator(
                value: event.fillRatio.clamp(0, 1),
                color: low ? context.palette.warning : colors.secondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.footer,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.all(Insets.lg),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: Sizes.avatar - Insets.sm,
            height: Sizes.avatar - Insets.sm,
            decoration: BoxDecoration(
              color: colors.primaryContainer,
              borderRadius: Radii.smAll,
            ),
            child: Icon(
              icon,
              size: Sizes.iconMd,
              color: colors.onPrimaryContainer,
            ),
          ),
          const SizedBox(width: Insets.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: context.text.titleSmall),
                const SizedBox(height: Insets.xxs),
                Text(
                  subtitle,
                  style: context.text.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                if (footer != null) ...[
                  const SizedBox(height: Insets.sm),
                  footer!,
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HostCard extends StatelessWidget {
  const _HostCard({required this.event});

  final Event event;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final initials = event.hostName
        .split(' ')
        .where((part) => part.isNotEmpty)
        .map((part) => part[0])
        .take(2)
        .join();
    return Container(
      padding: const EdgeInsets.all(Insets.lg),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLowest,
        borderRadius: Radii.lgAll,
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: Sizes.avatar / 2,
            backgroundColor: colors.secondaryContainer,
            child: Text(
              initials,
              style: context.text.titleMedium?.copyWith(
                color: colors.onSecondaryContainer,
              ),
            ),
          ),
          const SizedBox(width: Insets.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(event.hostName, style: context.text.titleMedium),
                const SizedBox(height: Insets.xs),
                Text(
                  event.hostBio,
                  style: context.text.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BookingBar extends ConsumerWidget {
  const _BookingBar({required this.event});

  final Event event;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ended = event.hasEndedAt(ref.watch(clockProvider)());
    final canBook = !ended && !event.isSoldOut;
    final label = ended
        ? 'Event has ended'
        : event.isSoldOut
        ? 'Sold out'
        : 'Book a place';

    return Container(
      decoration: BoxDecoration(
        color: context.colors.surfaceContainerLowest,
        boxShadow: context.palette.shadowLg,
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            Insets.xl,
            Insets.md,
            Insets.xl,
            Insets.md,
          ),
          child: Row(
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    formatPrice(event.pricePence),
                    style: context.text.headlineSmall,
                  ),
                  Text(
                    event.isFree ? 'No ticket needed' : 'per person',
                    style: context.text.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: Insets.xl),
              Expanded(
                child: FilledButton(
                  onPressed: canBook
                      ? () => context.push(Routes.bookEvent(event.id))
                      : null,
                  child: Text(label),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
