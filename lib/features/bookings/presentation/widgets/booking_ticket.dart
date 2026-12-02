import 'package:flutter/material.dart';

import '../../../../core/theme/theme_context.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/event_artwork.dart';
import '../../../../core/widgets/pills.dart';
import '../../../../core/widgets/pressable.dart';
import '../../../../core/widgets/ticket_shape.dart';
import '../../../events/presentation/widgets/event_card.dart';
import '../../application/bookings_providers.dart';

/// A booking drawn as a tear off ticket: event details above the
/// perforation, reference, tickets and amount paid on the stub below.
class BookingTicket extends StatelessWidget {
  const BookingTicket({required this.item, this.isPast = false, super.key});

  final BookedEvent item;
  final bool isPast;

  @override
  Widget build(BuildContext context) {
    final booking = item.booking;
    final event = item.event;
    final colors = context.colors;
    final heroTag = eventHeroTag('booking', booking.id);

    return Pressable(
      onTap: () => openEvent(context, event, heroTag: heroTag),
      semanticLabel:
          '${event.title}, ${formatDayAndTime(event.startsAt)}, ${event.venueName}. '
          '${formatTickets(booking.quantity)}, reference ${booking.id}',
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: colors.surfaceContainerLowest,
          shadows: context.palette.shadowSm,
          shape: TicketShape(
            stubHeight: Sizes.ticketStub,
            side: BorderSide(color: colors.outlineVariant),
          ),
        ),
        child: ExcludeSemantics(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(Insets.md),
                child: Row(
                  children: [
                    SizedBox.square(
                      dimension: Sizes.ticketThumbnail,
                      child: Hero(
                        tag: heroTag,
                        child: EventArtwork(
                          category: event.category,
                          seed: event.id,
                          borderRadius: Radii.mdAll,
                          muted: isPast,
                        ),
                      ),
                    ),
                    const SizedBox(width: Insets.lg),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  formatDayAndTime(
                                    event.startsAt,
                                  ).toUpperCase(),
                                  style: context.text.labelSmall?.copyWith(
                                    color: isPast
                                        ? colors.onSurfaceVariant
                                        : colors.primary,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: Insets.sm),
                              _StatusPill(isPast: isPast),
                            ],
                          ),
                          const SizedBox(height: Insets.xs),
                          Text(
                            event.title,
                            style: context.text.titleMedium,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: Insets.xxs),
                          Text(
                            '${event.venueName}, ${event.city}',
                            style: context.text.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: Insets.xl),
                child: DashedDivider(color: colors.outlineVariant),
              ),
              SizedBox(
                height: Sizes.ticketStub,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: Insets.xl),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: _StubField(label: 'REF', value: booking.id),
                      ),
                      Expanded(
                        flex: 2,
                        child: _StubField(
                          label: 'TICKETS',
                          value: '${booking.quantity}',
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: _StubField(
                          label: 'PAID',
                          value: formatPrice(booking.totalPence),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StubField extends StatelessWidget {
  const _StubField({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: context.text.labelSmall?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: Insets.xxs),
        Text(
          value,
          style: context.text.titleSmall,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.isPast});

  final bool isPast;

  @override
  Widget build(BuildContext context) {
    return isPast
        ? Pill(
            label: 'Attended',
            background: context.colors.surfaceContainerHigh,
            foreground: context.colors.onSurfaceVariant,
          )
        : Pill(
            label: 'Confirmed',
            background: context.palette.successContainer,
            foreground: context.palette.onSuccessContainer,
          );
  }
}
