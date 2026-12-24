# Gather

[![CI](https://github.com/CaptainBlain/gather/actions/workflows/ci.yml/badge.svg)](https://github.com/CaptainBlain/gather/actions/workflows/ci.yml)
![Flutter 3.32.5](https://img.shields.io/badge/Flutter-3.32.5-02569B)
![License: MIT](https://img.shields.io/badge/License-MIT-green)

Gather is a community and lifestyle events app built in Flutter. Members discover local run clubs, supper clubs, book clubs, climbing socials, pottery classes, comedy nights and family days across London, Manchester, Bristol and Birmingham, see them on a map, book a place in a few taps and keep track of their tickets. It is built the way a production app should be: a feature first architecture with clear seams for a real backend, a hand built design system, careful motion and accessibility, and a test suite that runs in CI on every push.

**[Try it in your browser](https://bls-gather-showcase.web.app)**: the web build, live on Cloud Firestore. See [Web](#web).

## Screenshots

Light mode: Discover, event detail, choosing tickets, test payment, booking confirmed, Bookings, Map and Profile.

<p>
  <img src="docs/screenshots/discover.png" alt="Discover" width="180">
  <img src="docs/screenshots/event-detail.png" alt="Event detail" width="180">
  <img src="docs/screenshots/booking-tickets.png" alt="Choosing tickets" width="180">
  <img src="docs/screenshots/booking-payment.png" alt="Test payment" width="180">
  <img src="docs/screenshots/booking-success.png" alt="Booking confirmed" width="180">
  <img src="docs/screenshots/bookings.png" alt="Bookings" width="180">
  <img src="docs/screenshots/map.png" alt="Map" width="180">
  <img src="docs/screenshots/profile.png" alt="Profile" width="180">
</p>

Dark mode, designed as its own palette rather than an inversion.

<p>
  <img src="docs/screenshots/discover-dark.png" alt="Discover in dark mode" width="180">
  <img src="docs/screenshots/event-detail-dark.png" alt="Event detail in dark mode" width="180">
  <img src="docs/screenshots/booking-tickets-dark.png" alt="Choosing tickets in dark mode" width="180">
  <img src="docs/screenshots/booking-payment-dark.png" alt="Test payment in dark mode" width="180">
  <img src="docs/screenshots/booking-success-dark.png" alt="Booking confirmed in dark mode" width="180">
  <img src="docs/screenshots/bookings-dark.png" alt="Bookings in dark mode" width="180">
  <img src="docs/screenshots/map-dark.png" alt="Map in dark mode" width="180">
  <img src="docs/screenshots/profile-dark.png" alt="Profile in dark mode" width="180">
</p>

Captured on an iPhone 17 Pro simulator by `tool/capture_screenshots.sh`, which drives the app with an integration test.

In a desktop browser the app sits in a phone width column beside a short introduction.

<p>
  <img src="docs/screenshots/web-desktop.png" alt="Gather in a desktop browser" width="720">
</p>

## Features

- **Discover**: search by title, venue, city or host, filter by category, swipe a featured carousel with parallax and a page indicator, and browse upcoming events with a staggered entrance, skeleton loading and pull to refresh.
- **Event detail**: a collapsing hero header that the card artwork flies into, date and time, venue, price, live availability, host profile and a pinned booking bar.
- **Booking flow**: choose one to four tickets, review a summary, pay with a clearly labelled test card, and finish on a confirmation with a celebratory tick and haptic feedback. Availability is checked again at confirmation, so a sold out event is handled gracefully.
- **Bookings**: upcoming and past tabs, tickets drawn as tear off stubs with a reference, ticket count and amount paid.
- **Map**: OpenStreetMap tiles through flutter_map (no API key), brand coloured pins with category icons, city shortcuts that glide the camera, and a card that slides up for the selected event.
- **Links to events**: `gather://event/<id>` opens an event in the app, and `/events/<id>` opens it in the browser. See [Links to events](#links-to-events).
- **Profile**: interests, event reminders, a light, dark or system appearance switch, and an optional account that keeps a guest's bookings.
- **Optional Firebase backend**: Cloud Firestore and Firebase Auth behind the same repository interfaces, with security rules tested on the emulator. See [Firebase backend](#firebase-backend).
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
    REPO --> FB["Cloud Firestore and Firebase Auth<br/>selected with GATHER_BACKEND"]
    REPO -.-> STRIPE["Future: Stripe in test mode<br/>behind PaymentService"]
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

- **Swappable data layer.** `EventsRepository` and `BookingsRepository` expose streams that map directly onto Firestore snapshot listeners. Creating a booking reserves the places in the same step: in memory for the demo, in one Firestore transaction for the live backend. `bootstrap.dart` picks the implementation at start up.
- **Dates that never go stale.** Seed events store a day offset and a local start time, resolved against the current date when the app starts, so the demo always has a full calendar.
- **A clock provider.** "Now" comes from a provider, so tests pin time and stay deterministic.
- **Booking as a state machine.** `BookingFlowController` moves through tickets, review and confirmed steps, keeps payment behind a `PaymentService` interface, and turns race conditions (places selling out mid booking) into a clear message.

## Tech stack

| Area | Choice |
| --- | --- |
| Framework | Flutter 3.32.5, Dart 3.8 |
| State | flutter_riverpod 3 (hand written providers, no code generation) |
| Backend | Cloud Firestore and Firebase Auth (anonymous, upgradable to email), optional |
| Navigation | go_router with a stateful shell route for the bottom navigation |
| Maps | flutter_map with OpenStreetMap tiles and latlong2 |
| Web | Flutter web on Firebase Hosting |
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

## Firebase backend

The app runs on bundled demo data by default (`GATHER_BACKEND=memory`), so it needs no setup and the tests never touch the network. Switch to Cloud Firestore with `GATHER_BACKEND=firebase`.

**How it fits together**

- `FirestoreEventsRepository` and `FirestoreBookingsRepository` implement the same interfaces as the in memory versions.
- Members are signed in anonymously with Firebase Auth when the app starts, so they can browse and book straight away.
- Profile offers **Create an account**, which links an email and password to that same anonymous user (`linkWithCredential`). The user id stays the same, so every booking carries over.
- A booking and the event's place count are written in one transaction, so places can never oversell.
- Firebase settings are passed as compile time defines (`lib/core/firebase/firebase_config.dart`), so no generated config file is checked in. `config/firebase.local.json`, `lib/firebase_options.dart`, `GoogleService-Info.plist` and `google-services.json` are all git ignored.

**Data model**

| Collection | Fields |
| --- | --- |
| `events/{eventId}` | title, category, summary, description, hostName, hostBio, venueName, address, city, location (geo point), startsAt (timestamp), durationMinutes, pricePence, capacity, spotsTaken, featured, lastBookingId |
| `bookings/{bookingId}` | userId, eventId, tickets, totalPence, paymentReference, createdAt (server timestamp) |

**Security rules** (`firestore.rules`)

- Events are readable by signed in members and cannot be edited, with one narrow exception: `spotsTaken` may rise by exactly the tickets of a booking the same member creates in the same write, and never past capacity.
- Bookings are readable only by their owner and are created only by their owner. Rules check that tickets are 1 to 4, `eventId` is a string, the total matches the event price, and `createdAt` is the server time. Bookings cannot be edited or deleted from the app.

**Running against your own project**

1. Create a Firebase project with Cloud Firestore, register an iOS app and an Android app (`com.brasslanternstudios.gather`), plus a web app if you want the browser build, and enable the **Anonymous** and **Email/Password** sign in providers under Authentication.
2. Write the local config (git ignored) from your registered apps:

   ```sh
   tool/write_firebase_config.sh <project-id> <ios-app-id> <android-app-id> [web-app-id] [account]
   ```

   or copy `config/firebase.example.json` to `config/firebase.local.json` and fill it in.
3. Deploy the rules and load the sample events:

   ```sh
   firebase deploy --only firestore:rules --project <project-id>
   cd firestore && npm install && npm run seed -- --project <project-id>
   ```

   The seed script writes as your Firebase CLI login, with dates relative to today. Re-run it to refresh the dates.
4. Run the app:

   ```sh
   flutter run --dart-define-from-file=config/firebase.local.json
   ```

**Local emulators**

No project needed. Ports are set in `firebase.json` (Firestore 8085, Auth 9199).

```sh
firebase emulators:start --project demo-gather
# in another terminal
cd firestore && npm install && npm run seed -- --emulator
flutter run --dart-define-from-file=config/firebase.emulator.json
```

On an Android emulator, add `--dart-define=FIREBASE_EMULATOR_HOST=10.0.2.2`.

To check the whole Firebase journey (anonymous sign in, booking under the rules, creating an account) on a simulator or device:

```sh
firebase emulators:exec --only firestore,auth --project demo-gather \
  "node firestore/seed.mjs --emulator && flutter test integration_test/firebase_flow_test.dart -d <device> --dart-define-from-file=config/firebase.emulator.json"
```

## Web

The same app builds for the browser. Live demo: **https://bls-gather-showcase.web.app**, hosted on Firebase Hosting and reading Cloud Firestore, with visitors signed in anonymously as on mobile.

```sh
flutter run -d chrome                     # demo data, no setup
flutter run -d chrome --dart-define-from-file=config/firebase.local.json
```

- **Layout.** On a desktop window (at least 720 by 560, driven by a mouse or trackpad) the app sits in a phone width column (`PhoneFrame` in `lib/core/widgets`) on a soft backdrop, with a short introduction beside it on wide screens. The app below sees a phone sized `MediaQuery`, so sheets and snack bars stay inside the column, and any keyboard or notch inset is passed through where it overlaps the column. Phones in either orientation, touch tablets and small windows get the app edge to edge.
- **Platform differences.** Haptics are a no-op in the browser, the first frame waits up to 4 seconds for the brand fonts so chips are measured with the right face, and the map uses the same OpenStreetMap tiles. The anonymous session is restored before the app signs in, so a returning visitor stays the same user and keeps their bookings.
- **Deploying.** Register a web app (`firebase apps:create WEB "Gather Web" --project <project-id>`), pass its id to `tool/write_firebase_config.sh`, then:

  ```sh
  tool/deploy_web.sh [account]
  ```

  The script builds with `GATHER_BACKEND=firebase` and only the web settings, then deploys Hosting only.
- **Caching.** The web build has no caching service worker (`--pwa-strategy=none`, and `web/flutter_bootstrap.js` registers none), so a returning visitor gets a new release on their next visit. A browser still holding the worker from an earlier build is served `tool/web/flutter_service_worker.js`, which clears its caches, unregisters itself and reloads the page. `firebase.json` serves `build/web` with a single page rewrite and sends `no-cache` for everything (pages, deep links, JavaScript, JSON), so the browser always revalidates. Images, fonts and wasm get `max-age=300, must-revalidate`, because Flutter's asset names are not content hashed.

CI builds the web target on every push (demo data, no secrets, no deploy).

## Links to events

| Link | Opens |
| --- | --- |
| `gather://event/<id>` | The event in the iOS or Android app, from a cold start or while it is running |
| `https://<host>/events/<id>` | The event in the web build |

Both go through one redirect in `lib/core/routing/deep_links.dart`, which turns the link into an in app location. Back from a linked event goes to Discover, a link to an event that no longer exists offers a way back to browsing, and a `gather://` link the app does not recognise opens Discover. On iOS the app delegate hands `gather://` links to the router itself, because firebase_auth would otherwise answer them by asking for a Firebase app that the demo build does not have. Web addresses use paths rather than `#` fragments, which relies on the single page rewrite in `firebase.json`.

With the demo data, on a simulator or an Android device:

```sh
xcrun simctl openurl booted "gather://event/evt-ldn-harvest-supper"
adb shell am start -a android.intent.action.VIEW -d "gather://event/evt-ldn-harvest-supper"
```

Opening `https` links in the installed app (Universal Links and Android App Links) is not set up yet: it needs association files on the web host.

## Testing

```sh
flutter analyze
flutter test
```

The suite covers:

- **Unit tests** for both repositories, the demo seed (every category, four cities, unique ids, no stale dates), formatters, the Discover filter providers and the booking flow controller, including a sold out race.
- **Link tests** for every form of event link, a cold start from a link, going back from a linked event and a link to a missing event.
- **A contrast test** that checks every text and container colour pair in both themes against WCAG AA.
- **Firestore mapping tests** for events and bookings.
- **A Firebase integration test** (`integration_test/firebase_flow_test.dart`) that runs the full guest to account journey against the emulators.
- **Security rules tests** (`firestore/rules.test.mjs`) that run against the Firestore emulator: reading, editing and booking as owners, other members and signed out visitors. Run them with `cd firestore && npm install && npm test` (needs Java and the Firebase CLI).
- **Widget tests** for every main screen: filtering Discover by category and search, event detail states, the full booking journey from Discover into Bookings, the Bookings tabs, map markers and the selected event card, and the Profile settings. The Discover test also runs Flutter's tap target and labelling guidelines.

CI runs formatting, analysis, tests, a web build and the rules tests on every push and pull request (`.github/workflows/ci.yml`).

### Screenshots

`integration_test/screenshots_test.dart` walks Discover, event detail, the booking flow, Bookings, the map and Profile in light and dark mode. On an iOS simulator:

```sh
xcrun simctl status_bar <udid> override --time 9:41
tool/capture_screenshots.sh <udid>
```

The script answers each capture request with `simctl`, so the images include the status bar, and writes them to `docs/screenshots/`. `flutter drive --driver test_driver/integration_test.dart --target integration_test/screenshots_test.dart` also works on any device, capturing the app window only.

## Roadmap

- Sign in with Apple and Google, and signing back in on a new device, with the profile stored per user.
- Booking cancellation, releasing places through the same transaction and rules pattern.
- Stripe in test mode behind the existing `PaymentService` interface.
- Push notifications for event reminders and waitlist places.
- Real event photography with cached network images, keeping the generated artwork as a placeholder.
- Golden tests with bundled fonts for pixel level regression checks.

## Licence

MIT. Copyright 2026 Brass Lantern Studios Ltd. See [LICENSE](LICENSE).
