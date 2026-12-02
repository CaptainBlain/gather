import 'package:flutter/material.dart';

import '../../../../core/theme/theme_context.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/date_badge.dart';
import '../../../../core/widgets/event_artwork.dart';
import '../../../../core/widgets/pills.dart';
import '../../../../core/widgets/pressable.dart';
import '../../domain/event.dart';
import 'event_card.dart';

/// Large swipeable cards for featured events. Neighbouring cards shrink
/// slightly and the artwork drifts for a parallax effect as you swipe.
class FeaturedCarousel extends StatefulWidget {
  const FeaturedCarousel({required this.events, super.key});

  final List<Event> events;

  @override
  State<FeaturedCarousel> createState() => _FeaturedCarouselState();
}

class _FeaturedCarouselState extends State<FeaturedCarousel> {
  final _controller = PageController(viewportFraction: 0.86);
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  double _offsetFor(int index) {
    if (!_controller.hasClients || !_controller.position.haveDimensions) {
      return (index - _page).toDouble();
    }
    return index - (_controller.page ?? 0);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: Sizes.featuredCardHeight,
          child: PageView.builder(
            controller: _controller,
            itemCount: widget.events.length,
            onPageChanged: (page) => setState(() => _page = page),
            itemBuilder: (context, index) => AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                final offset = _offsetFor(index).clamp(-1.0, 1.0);
                return Transform.scale(
                  scale: 1 - offset.abs() * 0.06,
                  child: _FeaturedCard(
                    event: widget.events[index],
                    parallax: offset,
                  ),
                );
              },
            ),
          ),
        ),
        const SizedBox(height: Insets.md),
        _PageIndicator(count: widget.events.length, current: _page),
      ],
    );
  }
}

class _FeaturedCard extends StatelessWidget {
  const _FeaturedCard({required this.event, required this.parallax});

  final Event event;

  /// -1 to 1, how far the card is from the centre of the carousel.
  final double parallax;

  @override
  Widget build(BuildContext context) {
    final heroTag = eventHeroTag('featured', event.id);
    const onArt = Colors.white;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Insets.sm),
      child: Pressable(
        onTap: () => openEvent(context, event, heroTag: heroTag),
        semanticLabel:
            'Featured: ${event.title}, ${formatDayAndTime(event.startsAt)}, '
            '${event.venueName}, ${formatPrice(event.pricePence)}',
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: Radii.xlAll,
            boxShadow: context.palette.shadowMd,
          ),
          child: ClipRRect(
            borderRadius: Radii.xlAll,
            child: ExcludeSemantics(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Hero(
                    tag: heroTag,
                    child: ClipRect(
                      // The artwork is drawn slightly oversized so it can
                      // drift against the card edges as the carousel moves.
                      child: Transform.translate(
                        offset: Offset(parallax * Insets.xl, 0),
                        child: Transform.scale(
                          scale: 1.2,
                          child: EventArtwork(
                            category: event.category,
                            seed: event.id,
                            layout: ArtworkLayout.card,
                            showScrim: true,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(Insets.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            DateBadge(date: event.startsAt),
                            const Spacer(),
                            PriceChip(pricePence: event.pricePence),
                          ],
                        ),
                        const Spacer(),
                        Pill(
                          label: event.category.label,
                          icon: event.category.icon,
                          background: Colors.white.withValues(
                            alpha: Opacities.soft,
                          ),
                          foreground: onArt,
                        ),
                        const SizedBox(height: Insets.sm),
                        Text(
                          event.title,
                          style: context.text.headlineSmall?.copyWith(
                            color: onArt,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: Insets.xs),
                        Text(
                          '${formatTime(event.startsAt)}  ·  ${event.venueName}, ${event.city}',
                          style: context.text.bodyMedium?.copyWith(
                            color: onArt.withValues(alpha: Opacities.high),
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PageIndicator extends StatelessWidget {
  const _PageIndicator({required this.count, required this.current});

  final int count;
  final int current;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Featured event ${current + 1} of $count',
      excludeSemantics: true,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < count; i++)
            AnimatedContainer(
              duration: Motion.medium,
              curve: Motion.standard,
              margin: const EdgeInsets.symmetric(horizontal: Insets.xxs),
              width: i == current
                  ? Sizes.indicatorDotActive
                  : Sizes.indicatorDot,
              height: Sizes.indicatorDot,
              decoration: BoxDecoration(
                color: i == current
                    ? context.colors.primary
                    : context.colors.outlineVariant,
                borderRadius: Radii.pillAll,
              ),
            ),
        ],
      ),
    );
  }
}
