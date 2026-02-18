import * as functions from "firebase-functions";
import * as admin from "firebase-admin";

if (!admin.apps.length) {
  admin.initializeApp();
}

const db = admin.firestore();
const BATCH_LIMIT = 499;

/**
 * Runs every 5 minutes.
 * Checks for notifications sent > 30 minutes ago without a started session.
 * Marks them as failed and resets the user's streak if needed.
 */
export const checkSessionTimeout = functions
  .region("europe-west1")
  .pubsub.schedule("*/5 * * * *")
  .timeZone("Europe/Paris")
  .onRun(async () => {
    const thirtyMinutesAgo = new Date(Date.now() - 30 * 60 * 1000);
    const cutoffTimestamp =
      admin.firestore.Timestamp.fromDate(thirtyMinutesAgo);

    const expiredNotifications = await db
      .collection("scheduledNotifications")
      .where("sent", "==", true)
      .where("sessionStarted", "==", false)
      .where("scheduledTime", "<=", cutoffTimestamp)
      .get();

    if (expiredNotifications.empty) return;

    const updates: Array<{
      ref: FirebaseFirestore.DocumentReference;
      data: Record<string, unknown>;
    }> = [];

    for (const notifDoc of expiredNotifications.docs) {
      const notif = notifDoc.data();

      // Check if user has a session today
      const now = new Date();
      const startOfDay = new Date(
        now.getFullYear(),
        now.getMonth(),
        now.getDate()
      );
      const endOfDay = new Date(startOfDay.getTime() + 24 * 60 * 60 * 1000);

      const sessions = await db
        .collection("readingSessions")
        .where("userId", "==", notif.userId)
        .where("date", ">=", admin.firestore.Timestamp.fromDate(startOfDay))
        .where("date", "<", admin.firestore.Timestamp.fromDate(endOfDay))
        .limit(1)
        .get();

      if (sessions.empty) {
        // No session started: reset streak
        updates.push({
          ref: db.collection("users").doc(notif.userId),
          data: { streak: 0 },
        });
      }

      // Mark notification as processed
      updates.push({
        ref: notifDoc.ref,
        data: { sessionStarted: true },
      });
    }

    // Commit in batches
    for (let i = 0; i < updates.length; i += BATCH_LIMIT) {
      const batch = db.batch();
      const chunk = updates.slice(i, i + BATCH_LIMIT);
      for (const op of chunk) {
        batch.update(op.ref, op.data);
      }
      await batch.commit();
    }

    console.log(
      `Processed ${expiredNotifications.size} expired notifications`
    );
  });
