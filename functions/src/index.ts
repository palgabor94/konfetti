import { onCall, HttpsError } from "firebase-functions/v2/https";
import { onSchedule } from "firebase-functions/v2/scheduler";
import { initializeApp } from "firebase-admin/app";
import { getDatabase } from "firebase-admin/database";

initializeApp();
const db = getDatabase();

// Consonant-only alphabet: no accidental words, unambiguous to read aloud.
const ALPHABET = "BCDFGHJKLMNPQRSTVWXZ";

function randomCode(): string {
  let c = "";
  for (let i = 0; i < 4; i++) {
    c += ALPHABET[Math.floor(Math.random() * ALPHABET.length)];
  }
  return c;
}

/** Allocates a free room code and creates the room shell. Host-only entry point. */
export const allocateRoomCode = onCall(async (req) => {
  if (!req.auth) throw new HttpsError("unauthenticated", "Sign in required");
  const gameId = String(req.data?.gameId ?? "");
  if (!/^[a-z_]{2,32}$/.test(gameId)) {
    throw new HttpsError("invalid-argument", "Bad gameId");
  }

  for (let attempt = 0; attempt < 5; attempt++) {
    const code = randomCode();
    const ref = db.ref(`rooms/${code}`);
    const result = await ref.transaction((current) =>
      current === null
        ? {
            meta: {
              gameId,
              state: "lobby",
              hostId: req.auth!.uid,
              createdAt: Date.now(),
              version: 1,
            },
          }
        : undefined
    );
    if (result.committed) return { code };
  }
  throw new HttpsError("resource-exhausted", "Could not allocate code");
});

/**
 * Deals secret roles server-side for games where the host client must not
 * see other players' secrets (needsServerDeal = true, e.g. werewolf).
 * v1 launch games (kem, hullam) deal on the host — this stays unused until
 * the werewolf module lands, but the seam exists from day one.
 */
export const dealSecretRoles = onCall(async (req) => {
  if (!req.auth) throw new HttpsError("unauthenticated", "Sign in required");
  // TODO(werewolf): validate caller is host, load role config, write
  // rooms/{code}/game/private/{pid} with admin rights, write public phase.
  throw new HttpsError("unimplemented", "No server-deal games yet");
});

/** Hourly cleanup: rooms older than 24h, or ended for more than 2h. */
export const cleanupRooms = onSchedule("every 60 minutes", async () => {
  const now = Date.now();
  const snap = await db.ref("rooms").get();
  const deletions: Promise<void>[] = [];
  snap.forEach((room) => {
    const meta = room.child("meta").val();
    if (!meta) return;
    const age = now - (meta.createdAt ?? 0);
    const dead =
      age > 24 * 3600_000 ||
      (meta.state === "ended" && age > 2 * 3600_000);
    if (dead) deletions.push(room.ref.remove());
  });
  await Promise.all(deletions);
});
