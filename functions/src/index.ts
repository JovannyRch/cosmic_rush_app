import * as admin from "firebase-admin";
import * as functions from "firebase-functions";

admin.initializeApp();
const db = admin.firestore();

// ═══════════════════════════════════════════════════════════
// 1. VALIDACIÓN DE SCORE (Callable)
// ═══════════════════════════════════════════════════════════

interface ScoreSubmission {
  score: number;
  distance: number;
  maxCombo: number;
  gameMode: string;
  durationSeconds: number;
  totalTaps: number;
  maxVelocity: number;
  displayName: string;
  countryCode: string;
  velocitySnapshots: number[];
}

// Constantes (deben coincidir con GameConfig en Flutter)
const MAX_TAPS_PER_SECOND = 15;
const MAX_VELOCITY = 300;
const MAX_MULTIPLIER = 5.0;

export const submitScore = functions.https.onCall(async (request) => {
  const uid = request.auth?.uid;
  if (!uid) {
    throw new functions.https.HttpsError(
      "unauthenticated",
      "Must be authenticated",
    );
  }

  const data = request.data as ScoreSubmission;

  // ── Anti-cheat validation ──────────────────────────────

  // 1. Duración
  if (data.gameMode === "oneMinute" && data.durationSeconds > 65) {
    throw new functions.https.HttpsError(
      "invalid-argument",
      "Duration exceeded",
    );
  }
  if (data.gameMode === "threeMinutes" && data.durationSeconds > 185) {
    throw new functions.https.HttpsError(
      "invalid-argument",
      "Duration exceeded",
    );
  }

  // 2. Taps por segundo
  if (data.durationSeconds > 0) {
    const avgTps = data.totalTaps / data.durationSeconds;
    if (avgTps > MAX_TAPS_PER_SECOND) {
      throw new functions.https.HttpsError("invalid-argument", "Taps too fast");
    }
  }

  // 3. Velocidad imposible
  if (data.maxVelocity > MAX_VELOCITY * 1.1) {
    throw new functions.https.HttpsError(
      "invalid-argument",
      "Velocity impossible",
    );
  }

  // 4. Score imposible
  const maxTheoreticalScore =
    MAX_VELOCITY * MAX_MULTIPLIER * data.durationSeconds * 1.2;
  if (data.score > maxTheoreticalScore) {
    throw new functions.https.HttpsError(
      "invalid-argument",
      "Score impossible",
    );
  }

  // 5. Combo imposible
  if (data.maxCombo > data.totalTaps) {
    throw new functions.https.HttpsError(
      "invalid-argument",
      "Combo impossible",
    );
  }

  // ── Guardar en leaderboards ────────────────────────────
  const now = new Date();
  const dailyKey = now.toISOString().slice(0, 10);
  const weekNumber = getISOWeek(now);
  const weeklyKey = `${now.getFullYear()}-W${String(weekNumber).padStart(2, "0")}`;

  const scoreData = {
    uid,
    displayName: data.displayName || "Anon",
    countryCode: data.countryCode || "",
    score: data.score,
    maxCombo: data.maxCombo,
    distance: data.distance,
    gameMode: data.gameMode,
    durationSeconds: data.durationSeconds,
    totalTaps: data.totalTaps,
    maxVelocity: data.maxVelocity,
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
  };

  const batch = db.batch();

  // Daily
  await upsertScore(batch, "leaderboard_daily", uid, data.gameMode, dailyKey, {
    ...scoreData,
    periodKey: dailyKey,
  });

  // Weekly
  await upsertScore(
    batch,
    "leaderboard_weekly",
    uid,
    data.gameMode,
    weeklyKey,
    { ...scoreData, periodKey: weeklyKey },
  );

  // All time
  await upsertScore(
    batch,
    "leaderboard_all_time",
    uid,
    data.gameMode,
    "all_time",
    { ...scoreData, periodKey: "all_time" },
  );

  // Ghost
  if (data.velocitySnapshots && data.velocitySnapshots.length > 0) {
    await upsertGhost(batch, uid, data);
  }

  await batch.commit();

  return { success: true };
});

async function upsertScore(
  batch: admin.firestore.WriteBatch,
  collection: string,
  uid: string,
  gameMode: string,
  periodKey: string,
  data: Record<string, unknown>,
) {
  const existing = await db
    .collection(collection)
    .where("uid", "==", uid)
    .where("gameMode", "==", gameMode)
    .where("periodKey", "==", periodKey)
    .limit(1)
    .get();

  if (existing.empty) {
    batch.set(db.collection(collection).doc(), data);
  } else {
    const existingScore = (existing.docs[0].data().score as number) || 0;
    if ((data.score as number) > existingScore) {
      batch.update(existing.docs[0].ref, data);
    }
  }
}

async function upsertGhost(
  batch: admin.firestore.WriteBatch,
  uid: string,
  data: ScoreSubmission,
) {
  const existing = await db
    .collection("ghosts")
    .where("uid", "==", uid)
    .where("gameMode", "==", data.gameMode)
    .limit(1)
    .get();

  const ghostData = {
    uid,
    displayName: data.displayName || "Ghost",
    countryCode: data.countryCode || "",
    score: data.score,
    maxCombo: data.maxCombo,
    gameMode: data.gameMode,
    velocitySnapshots: data.velocitySnapshots,
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
  };

  if (existing.empty) {
    batch.set(db.collection("ghosts").doc(), ghostData);
  } else {
    const existingScore = (existing.docs[0].data().score as number) || 0;
    if (data.score > existingScore) {
      batch.update(existing.docs[0].ref, ghostData);
    }
  }
}

// ═══════════════════════════════════════════════════════════
// 2. RESET LEADERBOARD DIARIO (Scheduled — cada día a 00:00 UTC)
// ═══════════════════════════════════════════════════════════

export const resetDailyLeaderboard = functions.pubsub
  .schedule("0 0 * * *")
  .timeZone("UTC")
  .onRun(async () => {
    await deleteOldEntries("leaderboard_daily", 2); // Mantener últimos 2 días
  });

// ═══════════════════════════════════════════════════════════
// 3. RESET LEADERBOARD SEMANAL (Scheduled — cada lunes a 00:00 UTC)
// ═══════════════════════════════════════════════════════════

export const resetWeeklyLeaderboard = functions.pubsub
  .schedule("0 0 * * 1")
  .timeZone("UTC")
  .onRun(async () => {
    await deleteOldEntries("leaderboard_weekly", 14); // Mantener últimas 2 semanas
  });

async function deleteOldEntries(collection: string, daysToKeep: number) {
  const cutoff = new Date();
  cutoff.setDate(cutoff.getDate() - daysToKeep);

  const oldDocs = await db
    .collection(collection)
    .where("createdAt", "<", admin.firestore.Timestamp.fromDate(cutoff))
    .limit(500)
    .get();

  if (oldDocs.empty) return;

  const batch = db.batch();
  oldDocs.docs.forEach((doc) => batch.delete(doc.ref));
  await batch.commit();

  // Recursivo si hay más de 500
  if (oldDocs.size === 500) {
    await deleteOldEntries(collection, daysToKeep);
  }
}

// ── Helper ───────────────────────────────────────────────

function getISOWeek(date: Date): number {
  const d = new Date(
    Date.UTC(date.getFullYear(), date.getMonth(), date.getDate()),
  );
  const dayNum = d.getUTCDay() || 7;
  d.setUTCDate(d.getUTCDate() + 4 - dayNum);
  const yearStart = new Date(Date.UTC(d.getUTCFullYear(), 0, 1));
  return Math.ceil(((d.getTime() - yearStart.getTime()) / 86400000 + 1) / 7);
}
