# Kém a csapatban (id: `kem`) — game spec

Spyfall-mechanic social deduction. 3–8 players, ~8 min rounds. Modes: both.
Free launch game #1.

## Setup

- Content pack: list of locations, each with 6–10 role names
  (`assets/content/kem/hu.json`). v1 ships 40 locations.
- One random player becomes the spy. Everyone else gets the same location +
  a distinct role at that location. Local deal (needsServerDeal = false —
  in pass-and-play the host phone deals anyway; in multi-device the host
  deals but host's own card is legitimate since the host plays too and the
  spy may be the host).

## Private state (per player)

- Non-spy: `{ location, role }`
- Spy: `{ isSpy: true }` + full location list (so they can bluff).

## Public state / phases

```
phase: dealing -> questioning -> voting -> reveal
timer: questioning has a countdown (default 8:00, configurable 5–10)
askOrder: current asker -> target (host screen shows "Anna → Peti")
```

- **questioning**: players verbally ask each other questions (real life!).
  The app only shows timer + current pair + a "Szavazás" button.
- Any player can trigger **voting** (action `call_vote`); spy can attempt a
  location guess at any time (action `spy_guess {locationId}`) which ends the
  round immediately.
- **voting**: everyone votes a suspect on their own device (joiner) or via
  pass-the-phone gate. Majority accusation → reveal.

## Scoring (per official-style rules, simplified)

- Spy wins (survives vote or guesses location): spy +2.
- Spy caught: everyone else +1, the player who called the vote +1 extra.

## Actions

| type        | payload            | who      |
|-------------|--------------------|----------|
| call_vote   | {}                 | anyone   |
| vote        | {suspectId}        | everyone |
| spy_guess   | {locationId}       | spy only |
| next_asker  | {targetId}         | current asker |

Reducer must reject: vote outside voting phase, spy_guess from non-spy,
duplicate votes.

## Pass-and-play specifics

- Dealing phase uses PrivateRevealGate in seat order.
- Voting also gated per player.

## UI notes

- Host screen during questioning is deliberately minimal (timer + pair) —
  the game happens between people; the phone is a prop.
- Spy's private screen must look identical in layout to non-spy screens
  (no shoulder-surfing tells): same colors, same element positions.
