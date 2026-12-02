import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/routing/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/theme_context.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/event_artwork.dart';
import '../../events/application/events_providers.dart';
import '../../events/domain/event.dart';
import '../../profile/application/profile_providers.dart';
import '../application/booking_flow_controller.dart';
import 'widgets/success_badge.dart';

class BookingFlowScreen extends ConsumerWidget {
  const BookingFlowScreen({required this.eventId, super.key});

  final String eventId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(bookingFlowProvider(eventId), (previous, next) {
      if (previous?.step != BookingStep.confirmed &&
          next.step == BookingStep.confirmed) {
        HapticFeedback.mediumImpact();
      } else if (previous?.errorMessage == null && next.errorMessage != null) {
        HapticFeedback.heavyImpact();
      }
    });

    final event = ref.watch(eventProvider(eventId)).value;
    final state = ref.watch(bookingFlowProvider(eventId));

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Close',
          icon: const Icon(Icons.close_rounded),
          onPressed: () => context.pop(),
        ),
        title: const Text('Book a place'),
      ),
      body: event == null
          ? const Center(
              child: EmptyState(
                icon: Icons.event_busy_rounded,
                title: 'Event not found',
                message: 'This event is no longer available to book.',
              ),
            )
          : Column(
              children: [
                _StepIndicator(step: state.step),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: Motion.slow,
                    switchInCurve: Motion.standard,
                    switchOutCurve: Motion.standard,
                    transitionBuilder: (child, animation) => FadeTransition(
                      opacity: animation,
                      child: SlideTransition(
                        position: Tween(
                          begin: const Offset(0.06, 0),
                          end: Offset.zero,
                        ).animate(animation),
                        child: child,
                      ),
                    ),
                    child: switch (state.step) {
                      BookingStep.tickets => _TicketsStep(
                        key: const ValueKey(BookingStep.tickets),
                        event: event,
                        state: state,
                      ),
                      BookingStep.review => _ReviewStep(
                        key: const ValueKey(BookingStep.review),
                        event: event,
                        state: state,
                      ),
                      BookingStep.confirmed => _ConfirmedStep(
                        key: const ValueKey(BookingStep.confirmed),
                        event: event,
                        state: state,
                      ),
                    },
                  ),
                ),
              ],
            ),
    );
  }
}

class _StepIndicator extends StatelessWidget {
  const _StepIndicator({required this.step});

  final BookingStep step;

  static const _labels = ['Tickets', 'Review and pay', 'Confirmed'];

  @override
  Widget build(BuildContext context) {
    final current = step.index;
    return Semantics(
      label: 'Step ${current + 1} of ${_labels.length}: ${_labels[current]}',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          Insets.xl,
          Insets.xs,
          Insets.xl,
          Insets.lg,
        ),
        child: Row(
          children: [
            for (var i = 0; i < _labels.length; i++) ...[
              if (i > 0) const SizedBox(width: Insets.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AnimatedContainer(
                      duration: Motion.medium,
                      curve: Motion.standard,
                      height: Insets.xs,
                      decoration: BoxDecoration(
                        color: i <= current
                            ? context.colors.primary
                            : context.colors.surfaceContainerHighest,
                        borderRadius: Radii.pillAll,
                      ),
                    ),
                    const SizedBox(height: Insets.sm),
                    Text(
                      _labels[i],
                      style: context.text.labelMedium?.copyWith(
                        color: i <= current
                            ? context.colors.onSurface
                            : context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Scrollable step content with a pinned action area at the bottom.
class _StepLayout extends StatelessWidget {
  const _StepLayout({
    required this.children,
    required this.actions,
    this.centred = false,
  });

  final List<Widget> children;
  final Widget actions;

  /// Keeps the first child at the top and centres the rest in the space
  /// left above the actions, so short steps do not leave a gap at the foot.
  final bool centred;

  static const _padding = EdgeInsets.fromLTRB(
    Insets.xl,
    0,
    Insets.xl,
    Insets.xl,
  );

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: centred
              ? CustomScrollView(
                  slivers: [
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Padding(
                        padding: _padding,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            children.first,
                            const Spacer(),
                            ...children.skip(1),
                            const Spacer(flex: 2),
                          ],
                        ),
                      ),
                    ),
                  ],
                )
              : ListView(padding: _padding, children: children),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              Insets.xl,
              0,
              Insets.xl,
              Insets.lg,
            ),
            child: SizedBox(width: double.infinity, child: actions),
          ),
        ),
      ],
    );
  }
}

class _EventSummary extends StatelessWidget {
  const _EventSummary({required this.event});

  final Event event;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(Insets.md),
      decoration: BoxDecoration(
        color: context.colors.surfaceContainerLow,
        borderRadius: Radii.lgAll,
        border: Border.all(color: context.colors.outlineVariant),
      ),
      child: Row(
        children: [
          SizedBox.square(
            dimension: Sizes.avatar + Insets.lg,
            child: EventArtwork(
              category: event.category,
              seed: event.id,
              borderRadius: Radii.mdAll,
            ),
          ),
          const SizedBox(width: Insets.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  event.title,
                  style: context.text.titleSmall,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: Insets.xxs),
                Text(
                  '${formatDayAndTime(event.startsAt)}  ·  ${event.venueName}',
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TicketsStep extends ConsumerWidget {
  const _TicketsStep({required this.event, required this.state, super.key});

  final Event event;
  final BookingFlowState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(bookingFlowProvider(event.id).notifier);
    final max = BookingFlowController.maxTicketsFor(event);
    final quantity = state.quantity;
    final helper = event.isSoldOut
        ? 'This event is sold out'
        : event.spotsLeft < BookingFlowController.maxTicketsPerBooking
        ? 'Only ${formatSpotsLeft(event.spotsLeft)}'
        : 'Up to ${BookingFlowController.maxTicketsPerBooking} per booking';

    return _StepLayout(
      centred: true,
      actions: FilledButton(
        onPressed: max < 1 ? null : controller.continueToReview,
        child: const Text('Continue'),
      ),
      children: [
        _EventSummary(event: event),
        Text(
          'How many places?',
          style: context.text.headlineMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: Insets.xs),
        Text(
          helper,
          style: context.text.bodyMedium?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: Insets.xl),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _StepperButton(
              icon: Icons.remove_rounded,
              tooltip: 'Remove a ticket',
              onPressed: quantity > 1
                  ? () => controller.setQuantity(quantity - 1, event: event)
                  : null,
            ),
            SizedBox(
              width: Sizes.featuredCardHeight / 3,
              child: AnimatedSwitcher(
                duration: Motion.medium,
                transitionBuilder: (child, animation) => ScaleTransition(
                  scale: CurvedAnimation(
                    parent: animation,
                    curve: Motion.emphasised,
                  ),
                  child: FadeTransition(opacity: animation, child: child),
                ),
                child: Text(
                  '$quantity',
                  key: ValueKey(quantity),
                  style: context.text.displayLarge,
                  textAlign: TextAlign.center,
                  semanticsLabel: formatTickets(quantity),
                ),
              ),
            ),
            _StepperButton(
              icon: Icons.add_rounded,
              tooltip: 'Add a ticket',
              onPressed: quantity < max
                  ? () => controller.setQuantity(quantity + 1, event: event)
                  : null,
            ),
          ],
        ),
        const SizedBox(height: Insets.xl),
        Center(
          child: Text(
            event.isFree
                ? 'Free event'
                : '${formatTickets(quantity)}  ·  ${formatPrice(event.pricePence * quantity)}',
            style: context.text.titleMedium,
          ),
        ),
      ],
    );
  }
}

class _StepperButton extends StatelessWidget {
  const _StepperButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton.outlined(
      tooltip: tooltip,
      onPressed: onPressed,
      iconSize: Sizes.iconLg,
      style: IconButton.styleFrom(
        minimumSize: const Size.square(Sizes.stepper),
        side: BorderSide(color: context.colors.outlineVariant),
      ),
      icon: Icon(icon),
    );
  }
}

class _ReviewStep extends ConsumerWidget {
  const _ReviewStep({required this.event, required this.state, super.key});

  final Event event;
  final BookingFlowState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(bookingFlowProvider(event.id).notifier);
    final total = event.pricePence * state.quantity;
    final colors = context.colors;
    final payLabel = event.isFree
        ? 'Confirm booking'
        : 'Pay ${formatPrice(total)} (test)';

    return _StepLayout(
      actions: Row(
        children: [
          OutlinedButton(
            onPressed: state.isSubmitting ? null : controller.backToTickets,
            child: const Text('Back'),
          ),
          const SizedBox(width: Insets.md),
          Expanded(
            child: FilledButton(
              onPressed: state.isSubmitting
                  ? null
                  : () => controller.confirm(event),
              child: AnimatedSwitcher(
                duration: Motion.fast,
                child: state.isSubmitting
                    ? SizedBox.square(
                        key: const ValueKey('submitting'),
                        dimension: Sizes.iconMd,
                        child: CircularProgressIndicator(
                          strokeWidth: Insets.xxs,
                          color: colors.onSurfaceVariant,
                          semanticsLabel: 'Processing payment',
                        ),
                      )
                    : Text(payLabel, key: const ValueKey('label')),
              ),
            ),
          ),
        ],
      ),
      children: [
        _EventSummary(event: event),
        const SizedBox(height: Insets.xl),
        Text('Summary', style: context.text.titleLarge),
        const SizedBox(height: Insets.md),
        Container(
          padding: const EdgeInsets.all(Insets.lg),
          decoration: BoxDecoration(
            color: colors.surfaceContainerLowest,
            borderRadius: Radii.lgAll,
            border: Border.all(color: colors.outlineVariant),
          ),
          child: Column(
            children: [
              _SummaryRow(label: 'Date', value: formatLongDay(event.startsAt)),
              _SummaryRow(
                label: 'Time',
                value: formatTimeRange(event.startsAt, event.endsAt),
              ),
              _SummaryRow(label: 'Venue', value: event.venueName),
              _SummaryRow(
                label: 'Tickets',
                value: '${state.quantity} x ${formatPrice(event.pricePence)}',
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: Insets.sm),
                child: Divider(),
              ),
              _SummaryRow(
                label: 'Total',
                value: formatPrice(total),
                emphasise: true,
              ),
            ],
          ),
        ),
        const SizedBox(height: Insets.xl),
        Text('Payment', style: context.text.titleLarge),
        const SizedBox(height: Insets.md),
        if (event.isFree)
          const _Notice(
            icon: Icons.celebration_rounded,
            message: 'This event is free, so there is nothing to pay.',
          )
        else ...[
          const _TestCard(),
          const SizedBox(height: Insets.md),
          const _Notice(
            icon: Icons.science_rounded,
            message:
                'Test payment. This is a demo app, so no card is charged and no money is taken.',
          ),
        ],
        AnimatedSwitcher(
          duration: Motion.medium,
          child: state.errorMessage == null
              ? const SizedBox(
                  key: ValueKey('no-error'),
                  width: double.infinity,
                )
              : Padding(
                  key: ValueKey(state.errorMessage),
                  padding: const EdgeInsets.only(top: Insets.md),
                  child: Semantics(
                    liveRegion: true,
                    child: Container(
                      padding: const EdgeInsets.all(Insets.md),
                      decoration: BoxDecoration(
                        color: colors.errorContainer,
                        borderRadius: Radii.mdAll,
                      ),
                      child: Text(
                        state.errorMessage!,
                        style: context.text.bodyMedium?.copyWith(
                          color: colors.onErrorContainer,
                        ),
                      ),
                    ),
                  ),
                ),
        ),
      ],
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.emphasise = false,
  });

  final String label;
  final String value;
  final bool emphasise;

  @override
  Widget build(BuildContext context) {
    final style = emphasise
        ? context.text.titleMedium
        : context.text.bodyMedium;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Insets.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: style?.copyWith(
              color: emphasise ? null : context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(width: Insets.lg),
          Expanded(
            child: Text(value, style: style, textAlign: TextAlign.end),
          ),
        ],
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.icon, required this.message});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.all(Insets.md),
      decoration: BoxDecoration(
        color: colors.tertiaryContainer,
        borderRadius: Radii.mdAll,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: Sizes.iconMd, color: colors.onTertiaryContainer),
          const SizedBox(width: Insets.md),
          Expanded(
            child: Text(
              message,
              style: context.text.bodyMedium?.copyWith(
                color: colors.onTertiaryContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A stylised card showing the test card number used for the demo payment.
class _TestCard extends ConsumerWidget {
  const _TestCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final name = ref.watch(memberProvider).name.toUpperCase();
    const onCard = Colors.white;
    final caption = context.text.labelSmall?.copyWith(
      color: onCard.withValues(alpha: Opacities.strong),
    );
    return Semantics(
      label: 'Test card ending 4242',
      excludeSemantics: true,
      child: AspectRatio(
        aspectRatio: 1.75,
        child: Container(
          padding: const EdgeInsets.all(Insets.xl),
          decoration: BoxDecoration(
            borderRadius: Radii.lgAll,
            boxShadow: context.palette.shadowMd,
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: AppColors.testCardGradient,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: Insets.xxl + Insets.sm,
                    height: Insets.xl + Insets.xs,
                    decoration: const BoxDecoration(
                      borderRadius: Radii.xsAll,
                      gradient: LinearGradient(
                        colors: AppColors.cardChipGradient,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: Insets.sm,
                      vertical: Insets.xxs,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: Radii.pillAll,
                      border: Border.all(
                        color: onCard.withValues(alpha: Opacities.medium),
                      ),
                    ),
                    child: Text(
                      'TEST MODE',
                      style: caption?.copyWith(color: onCard),
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Text(
                '4242  4242  4242  4242',
                style: context.text.titleLarge?.copyWith(
                  color: onCard,
                  letterSpacing: 1.5,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(height: Insets.md),
              Row(
                children: [
                  Expanded(child: Text(name, style: caption)),
                  Text('EXP 12/34', style: caption),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ConfirmedStep extends StatelessWidget {
  const _ConfirmedStep({required this.event, required this.state, super.key});

  final Event event;
  final BookingFlowState state;

  @override
  Widget build(BuildContext context) {
    final booking = state.booking!;
    final colors = context.colors;
    return _StepLayout(
      actions: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FilledButton(
            onPressed: () => context.go(Routes.bookings),
            child: const Text('View my bookings'),
          ),
          const SizedBox(height: Insets.sm),
          TextButton(
            onPressed: () => context.pop(),
            child: const Text('Back to event'),
          ),
        ],
      ),
      children: [
        const SizedBox(height: Insets.lg),
        const Center(child: SuccessBadge()),
        Text(
          "You're going",
          style: context.text.displaySmall,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: Insets.sm),
        Text(
          'Your ${formatTickets(booking.quantity)} for ${event.title} '
          'are saved in Bookings.',
          style: context.text.bodyLarge?.copyWith(
            color: colors.onSurfaceVariant,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: Insets.xl),
        Container(
          padding: const EdgeInsets.all(Insets.lg),
          decoration: BoxDecoration(
            color: colors.surfaceContainerLow,
            borderRadius: Radii.lgAll,
            border: Border.all(color: colors.outlineVariant),
          ),
          child: Column(
            children: [
              _SummaryRow(
                label: 'Booking reference',
                value: booking.id,
                emphasise: true,
              ),
              _SummaryRow(
                label: 'When',
                value: formatDayAndTime(event.startsAt),
              ),
              _SummaryRow(label: 'Where', value: event.venueName),
              _SummaryRow(
                label: 'Paid',
                value: formatPrice(booking.totalPence),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
