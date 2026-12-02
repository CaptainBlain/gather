# Gather

[![CI](https://github.com/OWNER/gather/actions/workflows/ci.yml/badge.svg)](https://github.com/OWNER/gather/actions/workflows/ci.yml)
![Flutter 3.32.5](https://img.shields.io/badge/Flutter-3.32.5-02569B)
![License: MIT](https://img.shields.io/badge/License-MIT-green)

Gather is a community and lifestyle events app built in Flutter. Members discover local run clubs, supper clubs, book clubs, climbing socials, pottery classes, comedy nights and family days across London, Manchester, Bristol and Birmingham, see them on a map, book a place in a few taps and keep track of their tickets. It is built the way a production app should be: a feature first architecture with clear seams for a real backend, a hand built design system, careful motion and accessibility, and a test suite that runs in CI on every push.

## Screenshots

| Discover | Event detail | Booking | Bookings |
| --- | --- | --- | --- |
| ![Discover](docs/screenshots/discover.png) | ![Event detail](docs/screenshots/event-detail.png) | ![Booking](docs/screenshots/booking.png) | ![Bookings](docs/screenshots/bookings.png) |

| Map | Profile | Discover (dark) | Event detail (dark) |
| --- | --- | --- | --- |
| ![Map](docs/screenshots/map.png) | ![Profile](docs/screenshots/profile.png) | ![Discover in dark mode](docs/screenshots/discover-dark.png) | ![Event detail in dark mode](docs/screenshots/event-detail-dark.png) |

## Features

- **Discover**: search by title, venue, city or host, filter by category, swipe a featured carousel with parallax and a page indicator, and browse upcoming events with a staggered entrance, skeleton loading and pull to refresh.
- **Event detail**: a collapsing hero header that the card artwork flies into, date and time, venue, price, live availability, host profile and a pinned booking bar.
- **Booking flow**: choose one to four tickets, review a summary, pay with a clearly labelled test card, and finish on a confirmation with a celebratory tick and haptic feedback. Availability is checked again at confirmation, so a sold out event is handled gracefully.
- **Bookings**: upcoming and past tabs, tickets drawn as tear off stubs with a reference, ticket count and amount paid.
- **Map**: OpenStreetMap tiles through flutter_map (no API key), brand coloured pins with category icons, city shortcuts that glide the camera, and a card that slides up for the selected event.
- **Profile**: interests, event reminders and a light, dark or system appearance switch.
- **Design system**: tokens for colour, type, spacing, radii, elevation and motion, with a dark theme designed in its own right. See [docs/DESIGN.md](docs/DESIGN.md).
- **Accessibility**: WCAG AA contrast checked in tests, 48 dp tap targets, semantic labels on cards, markers and controls.

All events, hosts and venues are illustrative. Payments run in test mode and no money is taken.

## Architecture

The code is organised by feature, and each feature is split into layers. Widgets only talk to Riverpod providers, providers only talk to repository interfaces, and the concrete data source is chosen once at start up.

```mermaid
flowchart TD
    UI["Presentation<br/>screens and widgets"] --> APP["Application<br/>Riverpod providers and controllers"]
    APP --> REPO["Repository interfaces<br/>EventsRepository, BookingsRepository, PaymentService"]
    REPO --> MEM["In memory implementations<br/>seeded from assets/data/events.json"]
    REPO -.-> FB["Future: Firestore and Stripe<br/>same interfaces"]
    APP --> DOMAIN["Domain models<br/>Event, Booking, Member"]
```

```
lib/
  core/            theme and tokens, routing, shared widgets, formatters
  features/
    events/        Discover, event detail and map
    bookings/      booking flow and Bookings
    profile/       member profile and settings
  app.dart         MaterialApp, themes and router
  main.dart        loads demo data and wires the repositories
```

A few decisions worth calling out:

- **Swappable data layer.** `EventsRepository` and `BookingsRepository` expose streams and a reservation call that map directly onto Firestore snapshot listeners and transactions. Replacing the two overrides in `main.dart` is all a live backend needs.
- **Dates that never go stale.** Seed events store a day offset and a local start time, resolved against the current date when the app starts, so the demo always has a full calendar.
- **A clock provider.** "Now" comes from a provider, so tests pin time and stay deterministic.
- **Booking as a state machine.** `BookingFlowController` moves through tickets, review and confirmed steps, keeps payment behind a `PaymentService` interface, and turns race conditions (places selling out mid booking) into a clear message.

## Tech stack

| Area | Choice |
| --- | --- |
| Framework | Flutter 3.32.5, Dart 3.8 |
| State | flutter_riverpod 3 (hand written providers, no code generation) |
| Navigation | go_router with a stateful shell route for the bottom navigation |
| Maps | flutter_map with OpenStreetMap tiles and latlong2 |
| Type | google_fonts (Fraunces and Plus Jakarta Sans) |
| Formatting | intl |
| Quality | flutter_lints plus stricter analyzer settings, flutter_test, GitHub Actions |

## Getting started

You need Flutter 3.32.5 (`flutter --version` to check).

```sh
flutter pub get
flutter run
```

No API keys or environment variables are required. The map loads public OpenStreetMap tiles, so it needs a network connection.

## Testing

```sh
flutter analyze
flutter test
```

The suite covers:

- **Unit tests** for both repositories, the demo seed (every category, four cities, unique ids, no stale dates), formatters, the Discover filter providers and the booking flow controller, including a sold out race.
- **A contrast test** that checks every text and container colour pair in both themes against WCAG AA.
- **Widget tests** for every main screen: filtering Discover by category and search, event detail states, the full booking journey from Discover into Bookings, the Bookings tabs, map markers and the selected event card, and the Profile settings. The Discover test also runs Flutter's tap target and labelling guidelines.

CI runs formatting, analysis and tests on every push and pull request (`.github/workflows/ci.yml`).

## Roadmap

- Firebase Auth for sign in, with the profile backed by the signed in user.
- Cloud Firestore implementations of the events and bookings repositories, with bookings written in a transaction.
- Stripe in test mode behind the existing `PaymentService` interface.
- Push notifications for event reminders and waitlist places.
- Real event photography with cached network images, keeping the generated artwork as a placeholder.
- Golden tests with bundled fonts for pixel level regression checks.

## Licence

MIT. Copyright 2026 Brass Lantern Studios Ltd. See [LICENSE](LICENSE).
