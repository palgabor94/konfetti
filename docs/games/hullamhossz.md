# Hullámhossz (id: `hullam`) — game spec

Wavelength-mechanic spectrum guessing. 2–8 players, ~15 min. Modes: both
(pass-and-play is the primary mode; multi-device optional in v1.1).
Free launch game #2.

## Setup

- Content pack: spectrum cards `{ left, right }` pairs, e.g.
  "hideg ↔ meleg", "alulértékelt ↔ túlértékelt". v1 ships 150 pairs (hu).
- Teams of 1–4; with 2–3 players play co-op scoring variant.

## Round flow

```
phase: clue -> guess -> score
```

1. **clue**: the psychic (rotating) privately sees the dial target position
   (0–100) on a hidden dial + the spectrum card. They say a clue OUT LOUD.
   Private screen gated in pass-and-play.
2. **guess**: their team rotates the on-screen dial to where they think the
   target is. Other team may bet left/right of the guess (v1.1; skip in v1).
3. **score**: reveal overlay: 4/3/2 points by distance bands, 0 outside.

## Public state

```
{ phase, card:{left,right}, psychicId, dialGuess: 0-100,
  reveal: {target, points} | null, scores: {teamA, teamB} }
```

Private (psychic only during clue): `{ target: 0-100 }`.

## Actions

| type       | payload      | who              |
|------------|--------------|------------------|
| set_guess  | {value:0-100}| guessing team    |
| lock_guess | {}           | guessing team    |
| next_round | {}           | host             |

## UI notes

- The dial is THE product here: build one polished reusable
  `SpectrumDial` widget (drag + haptics + reveal animation). This is the
  most TikTok-able visual in the launch set — the reveal moment must feel
  great and be screen-recordable.
- Reveal animation: needle sweep + color band bloom, < 1.2 s, no sound
  required (bars/parties are loud).
- First to 10 points wins; co-op variant: 7 rounds, sum score vs table.
