# Roadmap

## M0 — Foundations (target: ~1 week of evenings)
- Melos monorepo, shared package, CI (analyze + test).
- `PartyGame` + `GameSession` interfaces, `PassAndPlaySession` impl.
- Shell: game picker, player setup, `PrivateRevealGate`, timer, scoreboard.
- Design tokens from the UI concept (per-game color ramps, dark default).

Exit: an empty "demo game" runs end-to-end in pass-and-play.

## M1 — First playable (ship to TestFlight/internal track)
- `kem` module: reducer + tests, pass-and-play UI.
- `hullam` module: reducer + tests, SpectrumDial widget.
- hu ARB complete; store metadata drafts.

Exit: real living-room playtest with 4–6 people, both games. Collect: time to
first round, rules confusion points, laugh test.

## M2 — Multi-device
- Firebase project (dev + prod), anon auth, RTDB rules from infra/.
- `allocateRoomCode` + `cleanupRooms` functions, emulator test setup.
- `HostSession` + `JoinerSession`, presence/reconnect, lobby with QR.
- web/ joiner client: join flow + `kem` private views.

Exit: 1 host app + 7 browser joiners survive a full game including one forced
tab reload and one host network drop.

## M3 — Launch prep
- RevenueCat, paywall on locked game start, full-pack offer.
- `kamu` (Fibbage-mechanic) module — first PAID game. AI-generated hu question
  bank (500 questions), reviewed.
- Analytics funnel, crashlytics, store listings (hu ASO plan), landing page
  on the join domain (root URL = marketing, /j/* = joiner).

Exit: public launch HU, TikTok content pipeline running.

## M4+ — Post-launch backlog (order by data)
- Werewolf/One Night module (existing design doc) — needs dealSecretRoles.
- Gyilkos köztünk (Deception-mechanic) — TikTok crossover content.
- Tiltott szavak (Codenames-mechanic) with themed word packs (IAP packs).
- TV/spectator mode (open URL on smart TV), EN + regional locales,
  late-join support, host migration.
