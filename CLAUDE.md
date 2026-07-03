# Konfetti — CLAUDE.md

Mobile party game collection ("Jackbox in your pocket"). One Flutter host app,
joiners connect from their phone browser via QR code / 4-letter room code.
Every game also supports offline pass-and-play on a single phone.

Name: **Konfetti**. Still use `AppConfig.appName` everywhere — never hardcode the brand string in UI or data.

## Product model (do not violate)

- **Host = the Flutter app.** Shows shared state (lobby, QR, timers, results), owns payments and game selection. The host is also a player.
- **Joiners = web clients** (Flutter web build). They see ONLY private info (own role, own hand, input controls) + minimal status. Shared info lives on the host screen that everyone sits around.
- **Joiners never need to install anything and never pay.** Only the host pays (game unlocks / full pack). This is the growth engine — never gate the joiner side.
- **Pass-and-play fallback**: every game that can work on one phone must also work fully offline with local state.
- Target group size: 2–8 players. Session join must take < 15 seconds (scan QR → enter name → in lobby).

## Repo layout

```
konfetti/
  app/                  Flutter host app (iOS + Android)
  web/                  Flutter web joiner client (thin: private views only)
  packages/shared/      Pure Dart: models, GameSession, game logic (NO Flutter imports in /src/logic)
  functions/            Firebase Cloud Functions (TypeScript): room codes, role dealing, cleanup
  infra/                database.rules.json, firestore.rules, deploy scripts
  docs/                 Architecture + one spec per game in docs/games/
```

`app` and `web` both depend on `packages/shared`. Game logic lives in shared and
must be platform-agnostic and session-agnostic (see below). If you find yourself
importing Flutter inside game logic, stop and refactor.

## Core abstraction: GameSession

All game modules talk to `GameSession` (packages/shared/lib/src/game_session.dart)
and never to Firebase or local state directly. Three implementations:

| Impl                | Used by | State backing                          |
|---------------------|---------|----------------------------------------|
| `PassAndPlaySession`| app     | in-memory, single device               |
| `HostSession`       | app     | RTDB read/write, host resolves actions |
| `JoinerSession`     | web     | RTDB, sees `public` + own `private/`   |

A game is one class implementing `PartyGame` (see party_game.dart) + a pure
reducer `GameLogic` that maps `(state, action) -> state`. The reducer is the
single source of truth for rules and must be unit-testable without any session.
Write reducer tests BEFORE wiring UI for a new game.

## Data model (RTDB)

See docs/architecture.md for full detail. Summary:

```
rooms/{code}/meta        { gameId, state, hostId, createdAt, version }
rooms/{code}/players/{pid} { name, avatar, connected, lastSeen, isHost }
rooms/{code}/game/public   host-rendered shared state
rooms/{code}/game/private/{pid}  roles, hands — readable only by that player
rooms/{code}/actions/{push}  { pid, type, payload, ts } — joiners write here ONLY
```

Resolution: the **host app is the referee** (applies actions via GameLogic,
writes back public/private). Cloud Functions handle only what the host must not
see or control: room code allocation, secret role dealing (Werewolf), scheduled
room cleanup (24h TTL).

## Conventions

- Flutter: latest stable, Riverpod for state, go_router, `flutter_lints` strict.
- Localization: ALL user-facing strings via ARB (`hu` is the source language,
  `en` second). Never hardcode strings, including in the web client.
- Content (word lists, locations, questions) lives in versioned JSON under
  `packages/shared/assets/content/{gameId}/{locale}.json` — NOT in code. Content
  is AI-generated offline and reviewed; never generate content at runtime in v1.
- IAP via RevenueCat. Entitlement ids: `game.<gameId>`, `full_pack`.
- Web joiner bundle must stay lean: no game logic it doesn't need, deferred
  loading per game, HTML renderer. Budget: first load < 2.5 MB gzipped.
- Analytics events are defined once in `packages/shared/lib/src/analytics_events.dart`
  and mirrored in functions. Key funnel: room_created → qr_scanned → player_joined
  → game_started → game_finished → paywall_viewed → purchase.
- Commit style: conventional commits. One game module = one PR.

## Testing

- `packages/shared`: pure Dart unit tests for every reducer. Golden rule: a full
  game can be simulated in a test by feeding actions to the reducer.
- Session layer: fake RTDB via `firebase_database_mocks` or an in-memory adapter.
- App/web: widget tests for lobby + join flow, integration test for
  create→join→start happy path against the Firebase emulator.
- Run everything with `melos run test` from repo root.

## Commands

```
melos bootstrap                # link packages
melos run test                 # all tests
melos run analyze              # lints
firebase emulators:start       # RTDB + functions locally (from /functions)
flutter run                    # from /app (host)
flutter run -d chrome          # from /web (joiner)
cd functions && npm run deploy # deploy functions + rules
```

## Guardrails

- Never write joiner-visible secrets into `game/public`.
- Never trust joiner input: every action is validated in the reducer.
- Room codes: 4 uppercase letters, no vowels (avoids accidental words), allocated
  server-side, collision-checked.
- Screens must survive: app backgrounding, joiner tab reload, host network blip.
  Reconnect logic is in the session layer — game modules must not implement it.
- Do not add a game to the shell without a spec in docs/games/ first.
