import * as functions from "firebase-functions";
import * as admin from "firebase-admin";

if (!admin.apps.length) {
  admin.initializeApp();
}

const db = admin.firestore();

/**
 * Runs every 5 minutes.
 * Checks for notifications sent > 30 minutes ago without a started session.
 * Marks them as failed and resets the user's streak if needed.
 */
export const checkSessionTimeout = functions.pubsub
  .schedule("*/5 * * * *")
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

    const batch = db.batch();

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
        const userRef = db.collection("users").doc(notif.userId);
        batch.update(userRef, { streak: 0 });
      }

      // Mark notification as processed
      batch.update(notifDoc.ref, { sessionStarted: true });
    }

    await batch.commit();
    console.log(
      `Processed ${expiredNotifications.size} expired notifications`
    );
  });
