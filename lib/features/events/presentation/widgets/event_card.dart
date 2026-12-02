import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/routes.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/date_badge.dart';
import '../../../../core/widgets/event_artwork.dart';
import '../../../../core/widgets/pills.dart';
import '../../../../core/widgets/pressable.dart';
import '../../domain/event.dart';

/// Builds a Hero tag that is unique to where the artwork is shown, so the
/// same event can appear in the carousel and the list at once.
String eventHeroTag(String source, String eventId) => '$source-$eventId';

/// Opens the event detail page, flying the artwork with the given hero tag.
void openEvent(BuildContext context, Event event, {required String heroTag}) =>
    context.push(Routes.event(event.id), extra: heroTag);

/// The standard event row: artwork with a date badge, then category and
/// time, title, venue, price and availability.
class EventCard extends StatelessWidget {
  const EventCard({required this.event, this.heroSource = 'list', super.key});

  final Event event;
  final String heroSource;

  @override
  Widget build(BuildContext context) {
    final heroTag = eventHeroTag(heroSource, event.id);
    final colors = context.colors;

    return Pressable(
      onTap: () => openEvent(context, event, heroTag: heroTag),
      semanticLabel:
          '${event.title}, ${formatDayAndTime(event.startsAt)}, ${event.venueName}, '
          '${formatPrice(event.pricePence)}, ${formatSpotsLeft(event.spotsLeft)}',
      child: Container(
        padding: const EdgeInsets.all(Insets.md),
        decoration: BoxDecoration(
          color: colors.surfaceContainerLowest,
          borderRadius: Radii.lgAll,
          border: Border.all(color: colors.outlineVariant),
          boxShadow: context.palette.shadowSm,
        ),
        child: ExcludeSemantics(
          child: Row(
            children: [
              SizedBox.square(
                dimension: Sizes.thumbnail,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Hero(
                      tag: heroTag,
                      child: EventArtwork(
                        category: event.category,
                        seed: event.id,
                        borderRadius: Radii.mdAll,
                      ),
                    ),
                    Positioned(
                      left: Insets.sm,
                      top: Insets.sm,
                      child: DateBadge(date: event.startsAt, compact: true),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: Insets.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${event.category.label.toUpperCase()}  ·  ${formatTime(event.startsAt)}',
                      style: context.text.labelSmall?.copyWith(
                        color: colors.primary,
                      ),
                    ),
                    const SizedBox(height: Insets.xs),
                    Text(
                      event.title,
                      style: context.text.titleMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: Insets.xs),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.place_outlined,
                          size: Sizes.iconSm,
                          color: colors.onSurfaceVariant,
                        ),
                        const SizedBox(width: Insets.xs),
                        Expanded(
                          child: Text(
                            '${event.venueName}, ${event.city}',
                            style: context.text.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: Insets.sm),
                    Wrap(
                      spacing: Insets.sm,
                      runSpacing: Insets.xs,
                      children: [
                        PriceChip(pricePence: event.pricePence),
                        SpotsPill(event: event),
                      ],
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
}
