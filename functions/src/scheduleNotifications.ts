import * as functions from "firebase-functions";
import * as admin from "firebase-admin";

if (!admin.apps.length) {
  admin.initializeApp();
}

const db = admin.firestore();

/**
 * Runs every night at 00:00 UTC.
 * For each user, generates a random notification time within their preferred window.
 */
export const scheduleNotifications = functions.pubsub
  .schedule("0 0 * * *")
  .timeZone("Europe/Paris")
  .onRun(async () => {
    const usersSnapshot = await db.collection("users").get();

    const batch = db.batch();
    const now = new Date();
    const today = new Date(now.getFullYear(), now.getMonth(), now.getDate());

    for (const userDoc of usersSnapshot.docs) {
      const user = userDoc.data();
      const startHour = user.preferredTimeStart ?? 8;
      const endHour = user.preferredTimeEnd ?? 22;

      // Generate random hour within [startHour, endHour)
      const randomHour =
        startHour + Math.floor(Math.random() * (endHour - startHour));
      const randomMinute = Math.floor(Math.random() * 60);

      const scheduledTime = new Date(today);
      scheduledTime.setHours(randomHour, randomMinute, 0, 0);

      const notifRef = db.collection("scheduledNotifications").doc();
      batch.set(notifRef, {
        userId: userDoc.id,
        scheduledTime: admin.firestore.Timestamp.fromDate(scheduledTime),
        sent: false,
        sessionStarted: false,
        createdAt: admin.firestore.FieldValue.serverTimestamp(),
      });
    }

    await batch.commit();
    console.log(
      `Scheduled notifications for ${usersSnapshot.size} users`
    );
  });

/**
 * Runs every minute.
 * Sends FCM notifications for scheduled notifications whose time has passed.
 */
export const sendDueNotifications = functions.pubsub
  .schedule("* * * * *")
  .timeZone("Europe/Paris")
  .onRun(async () => {
    const now = admin.firestore.Timestamp.now();

    const dueNotifications = await db
      .collection("scheduledNotifications")
      .where("sent", "==", false)
      .where("scheduledTime", "<=", now)
      .get();

    if (dueNotifications.empty) return;

    const batch = db.batch();

    for (const notifDoc of dueNotifications.docs) {
      const notif = notifDoc.data();
      const userDoc = await db.collection("users").doc(notif.userId).get();
      const user = userDoc.data();

      if (user?.fcmToken) {
        try {
          await admin.messaging().send({
            token: user.fcmToken,
            notification: {
              title: "C'est l'heure de lire !",
              body: "Vous avez 30 minutes pour commencer votre lecture quotidienne.",
            },
            data: {
              type: "reading_reminder",
              notificationId: notifDoc.id,
            },
            android: {
              priority: "high",
            },
            apns: {
              payload: {
                aps: {
                  sound: "default",
                  badge: 1,
                },
              },
            },
          });
        } catch (error) {
          console.error(
            `Failed to send notification to user ${notif.userId}:`,
            error
          );
        }
      }

      batch.update(notifDoc.ref, { sent: true });
    }

    await batch.commit();
    console.log(`Sent ${dueNotifications.size} notifications`);
  });
