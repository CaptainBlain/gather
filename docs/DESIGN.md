# Gather design system

Gather should feel like a warm, editorial lifestyle brand rather than a utility. Everything visual comes from tokens in `lib/core/theme`, and widgets read them through `context.colors`, `context.text` and `context.palette` (see `theme_context.dart`). Widgets do not hard code colours, sizes or durations.

## Principles

1. **Warm and human.** Terracotta, cream and deep teal instead of default Material purple and grey. Rounded shapes, soft shadows.
2. **Content first.** Event artwork carries the colour; chrome stays quiet so cards and calls to action stand out.
3. **One clear action per screen.** Each screen has a single filled button for the primary action. Secondary actions are outlined or text buttons.
4. **Motion explains.** Animation shows where things come from (the hero image), what changed (the ticket count) or that something worked (the booking tick). It is short, eased and never blocks input.
5. **Accessible by default.** AA contrast, 48 dp targets and semantic labels are part of the components, not an afterthought.

## Colour

Defined in `app_colors.dart` (Material roles) and `app_palette.dart` (extra semantic roles), each with light and dark variants.

| Role | Light | Dark | Use |
| --- | --- | --- | --- |
| Primary | `#BF4E28` terracotta | `#FFAE8F` coral | Primary buttons, links, active states |
| Primary container | `#FFDCCB` | `#7A2E14` | Paid price chips, info icon tiles, nav indicator |
| Secondary | `#1F6F6B` deep teal | `#8FD3CB` | Progress, host avatars, free price chips |
| Tertiary | `#85560A` ochre | `#F3BD6E` | Notices such as the test payment banner |
| Surface | `#FFFAF6` cream | `#16110E` warm charcoal | Page background |
| Surface containers | `#FFFFFF` to `#EBDDD4` | `#100C0A` to `#38302C` | Cards, fields, segmented controls |
| Inverse surface | `#382E29` | `#F2E4DC` | Selected chips and tabs |
| Success | `#2E7D4F` on `#D5F0DC` | `#8AD5A4` on `#1C4A30` | Confirmed bookings, plenty of places |
| Warning | `#9A6200` on `#FFE6B3` | `#F5C46B` on `#5A3F0C` | Few places left |
| Error | `#B3261E` on `#F9DEDC` | `#F2B8B5` on `#8C1D18` | Sold out, failed booking |

The dark scheme is designed separately rather than inverted. Surfaces are warm charcoal with a slight red bias, so the brand still feels warm at night, and the brand colour lifts to a softer coral that keeps contrast on dark backgrounds. Map tiles are darkened in dark mode so the map does not glare.

Fixed gradients (`brandGradient` for the profile header, `testCardGradient` for the payment card) do not change with the theme, so white text on them is always legible.

`test/core/theme_contrast_test.dart` checks every text and container pair above against WCAG AA (4.5:1) in both themes.

## Type

Defined in `app_typography.dart`.

| Style | Face | Size / line height | Use |
| --- | --- | --- | --- |
| Display large to small | Fraunces 600 | 52 to 34 | Screen titles such as "Find your people" and "You're going" |
| Headline large to small | Fraunces 600 | 30 to 22 | Event titles, section headers, prices |
| Title large to small | Plus Jakarta Sans 700 | 20 to 14 | Card titles, list rows |
| Body large to small | Plus Jakarta Sans 400 to 500 | 16 to 12 | Descriptions, metadata |
| Label large to small | Plus Jakarta Sans 700 | 14 to 11 | Buttons, chips, eyebrows (small caps style labels use `labelSmall` with tracking) |

Fraunces gives headings an editorial, slightly playful character. Plus Jakarta Sans stays crisp at small sizes. Tests pass `useGoogleFonts: false` so no fonts are fetched over the network; sizes and weights are the same either way.

## Spacing, radii and sizes

From `tokens.dart`.

- **Spacing (`Insets`)**: 2, 4, 8, 12, 16, 24, 32, 48. Screen gutters are 24.
- **Radii (`Radii`)**: 6, 10, 14, 20, 28 and pill. Cards use 20, hero surfaces 28, chips and buttons are pills.
- **Sizes (`Sizes`)**: 48 dp minimum tap target, 56 dp primary buttons and steppers, 104 dp card thumbnails, 300 dp featured cards, 360 dp detail hero.
- **Opacity (`Opacities`)**: 0.06, 0.12, 0.24, 0.5, 0.72, 0.9 for grain, patterns, scrims and glass surfaces.

## Elevation

Shadows live in `AppPalette` so they can differ by theme.

| Token | Use |
| --- | --- |
| `shadowSm` | Resting cards, date badges |
| `shadowMd` | Featured cards, map pins, the map header, the payment card |
| `shadowLg` | Floating bars and the map event card |

Light mode shadows are tinted brown rather than black so they sit naturally on cream. Dark mode relies on stronger, neutral shadows plus lighter surface containers to separate layers.

## Motion

From `Motion` in `tokens.dart`: 150 ms (fast), 250 ms (medium), 400 ms (slow), with `easeOutCubic` as the standard curve and `easeOutBack` for playful emphasis.

| Moment | Treatment |
| --- | --- |
| Card to detail | Hero flight of the artwork into a collapsing, stretchy header |
| Discover list | Staggered fade and lift, 45 ms apart, capped at eight items |
| Featured carousel | Neighbouring cards scale down and the artwork drifts for parallax |
| Tab changes | The incoming tab fades in |
| Booking steps | Cross fade with a short horizontal slide; the ticket count springs |
| Booking confirmed | Disc springs in, tick draws itself, a ring of dots bursts out, plus a haptic tap |
| Map | Camera glides between cities and to the chosen pin; the event card slides up |
| Cards | Press shrinks the card to 97 percent for tactile feedback |

## Components

| Component | File | Notes |
| --- | --- | --- |
| `EventArtwork` | `core/widgets/event_artwork.dart` | Generated cover art drawn as a small illustration: category gradient sky, a sun disc with a halo, a faint seeded pattern, three layers of rolling hills and fine grain. The category mark is deliberately quiet and placed per layout (`thumbnail`, `card`, `hero`) so it never sits behind titles, badges or price chips. Seeded by event id so each event differs but stays stable. Optional scrim (clear at the top, 85 percent black at the foot) for text, and a muted mode for past events. |
| `DateBadge` | `core/widgets/date_badge.dart` | Month and day tile laid over artwork. |
| `PriceChip`, `SpotsPill` | `core/widgets/pills.dart` | Price in primary or secondary containers. Availability is green, amber at five places or 80 percent full, red when sold out. |
| `EventCard` | `features/events/presentation/widgets/event_card.dart` | Standard card anatomy: artwork with date badge, category and time eyebrow, title, venue, price and availability. |
| `FeaturedCarousel` | `features/events/presentation/widgets/featured_carousel.dart` | Large cards, page indicator, scale and parallax. |
| `BookingTicket` | `features/bookings/presentation/widgets/booking_ticket.dart` | Tear off ticket shape (`TicketShape`) with a dashed perforation. |
| `EventMarker` | `features/events/presentation/widgets/event_marker.dart` | Brand pin with category icon and selected state. |
| `EmptyState` | `core/widgets/empty_state.dart` | Illustration built from layered circles, a tilted card and accent dots, with a friendly message and an optional action. |
| `Shimmer`, `SkeletonBox` | `core/widgets/skeleton.dart` | Loading placeholders that match the real layout. |
| `SuccessBadge` | `features/bookings/presentation/widgets/success_badge.dart` | The booking confirmation animation. |

## Accessibility

- Contrast: all text pairs meet WCAG AA in both themes (tested).
- Touch: every interactive element is at least 48 by 48 dp; the Discover widget test runs Flutter's tap target and labelling guidelines.
- Screen readers: cards, markers, the payment card, stats and the step indicator expose one clear label each, decorative layers are excluded, and section titles are marked as headers. Booking errors are announced as a live region.
- Text scaling: layouts use flexible rows and ellipsis rather than fixed heights for text.
