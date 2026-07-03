# Architecture

## Overview

```
┌─────────────────┐         ┌──────────────────────┐
│  Host (Flutter) │◄───────►│  Firebase RTDB        │◄──────► Joiner 1..7
│  - lobby + QR   │         │  rooms/{code}/...     │         (Flutter web,
│  - shared view  │         └──────────────────────┘          browser)
│  - referee      │                   ▲
│  - payments     │                   │
└─────────────────┘         ┌──────────────────────┐
                            │ Cloud Functions       │
                            │ - allocateRoomCode    │
                            │ - dealSecretRoles     │
                            │ - cleanupRooms (cron) │
                            └──────────────────────┘
```

Firestore is used only for persistent data (profiles, purchases mirror,
content versions). All live game traffic is RTDB (latency + onDisconnect).

## Room lifecycle

1. **Create.** Host taps "Új szoba" → callable `allocateRoomCode(gameId)`
   → function picks a free 4-letter code (consonants only), writes
   `rooms/{code}/meta {gameId, state:"lobby", hostId, createdAt, version:1}`
   and returns the code. Host subscribes to the room.
2. **Join — two paths, one destination.** Both converge on the web route
   `/j/:code`; everything after is identical.
   - **QR path (primary):** the host lobby screen shows a QR encoding
     `https://<domain>/j/{code}`. Joiners scan it with their NATIVE camera app
     (no install, iOS/Android recognize QR out of the box), tap the link,
     land on the name picker with the code already applied.
   - **Manual code path (fallback):** the web root `https://<domain>/` IS the
     code entry screen — four large letter boxes, nothing else. Typing the
     code navigates to `/j/{code}`. Codes are consonant-only so they can be
     shouted across a table without ambiguity. Show the code in large type
     next to the QR on the host screen at all times.
   After landing: web client signs in with Firebase anonymous auth, writes
   `players/{pid} {name, avatar, connected:true}`. `pid` = anon uid; stored in
   localStorage for reconnect. RTDB rules cap players at 8 and reject joins
   when `meta.state != "lobby"` (late joins are a per-game opt-in later, not
   v1). Invalid/expired code on either path → friendly error on the code
   entry screen with the typed code preserved.
3. **Start.** Host validates min players, writes `meta.state = "playing"` and the
   initial `game/public`. For games with secret roles the host calls
   `dealSecretRoles` which writes `game/private/{pid}` server-side.
4. **Play loop.** Joiners push to `actions/`. Host listens, runs
   `GameLogic.reduce(state, action)`, writes resulting `public` and `private`
   diffs, marks the action processed. Invalid actions are ignored (and logged).
5. **End.** Host writes `meta.state = "ended"` + results into `public`. Rematch
   = new round inside the same room (same code, players kept).
6. **Cleanup.** Scheduled function deletes rooms with `createdAt > 24h` or
   `state == "ended"` for > 2h.

## Presence & reconnect

- Every client sets `players/{pid}/connected = true` and registers
  `onDisconnect().update({connected:false, lastSeen: SERVER_TIMESTAMP})`.
- Joiner reload: anon auth persists in the browser; on load, if localStorage has
  `{code, pid}` and the room is live, rejoin silently into the same seat.
- Host visibility: lobby and in-game UI show a "reconnecting" badge per player.
  Games decide via spec what happens on prolonged absence (skip turn / pause).
- Host drop: room pauses. v1 has NO host migration (the host phone is the
  console and the payer). If `meta` host is disconnected > 60s, joiners see
  "A host kapcsolata megszakadt".

## Security rules (summary — full file in infra/database.rules.json)

- `meta`, `game/public`: read by any authed member of the room, write host only.
- `players/{pid}`: write only own node; name length + player count validated.
- `game/private/{pid}`: read/write only `auth.uid == pid` (host writes via its
  own uid check; secret-role games write via function with admin rights).
- `actions`: create-only for room members, no edits/deletes; payload < 2 KB.

## Pass-and-play mode

`PassAndPlaySession` implements the same `GameSession` interface with a local
in-memory store. Private info is handled by "hand the phone to X" interstitial
screens (shared widget: `PrivateRevealGate`). No auth, no network. Game modules
cannot tell which session they run in — that is the acceptance test for the
abstraction.

## Web joiner client

- Flutter web, HTML renderer, deferred imports per game module.
- Routes: `/` (code entry — the landing page IS the four-letter input),
  `/j/:code` (name + avatar picker), `/play` (active game controller).
- Keep it dumb: renders `private/{pid}` + a status strip derived from `public`
  (whose turn, phase name). All layout optimized for one-hand portrait use.

## Monetization wiring

- RevenueCat on the host app only. Entitlements: `game.<id>`, `full_pack`.
- Free tier: 2 games fully free (see roadmap). Locked games are fully visible
  and playable up to the lobby, paywall on "Start" — the group's presence is
  the conversion pressure.
- Price localization: HU price points ~990–1290 Ft per game, ~3990 Ft full pack;
  EUR 2.99 / 7.99 elsewhere. Configure via RevenueCat offerings, not code.
