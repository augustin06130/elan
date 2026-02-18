import * as functions from "firebase-functions";
import * as admin from "firebase-admin";

if (!admin.apps.length) {
  admin.initializeApp();
}

const db = admin.firestore();
const BATCH_LIMIT = 499;

/**
 * Runs every night at 00:00 Europe/Paris.
 * For each user, generates a random notification time within their preferred window.
 */
export const scheduleNotifications = functions
  .region("europe-west1")
  .pubsub.schedule("0 0 * * *")
  .timeZone("Europe/Paris")
  .onRun(async () => {
    const usersSnapshot = await db.collection("users").get();

    const now = new Date();
    const today = new Date(now.getFullYear(), now.getMonth(), now.getDate());

    const ops: Array<{
      ref: FirebaseFirestore.DocumentReference;
      data: Record<string, unknown>;
    }> = [];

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

      ops.push({
        ref: db.collection("scheduledNotifications").doc(),
        data: {
          userId: userDoc.id,
          scheduledTime: admin.firestore.Timestamp.fromDate(scheduledTime),
          sent: false,
          sessionStarted: false,
          createdAt: admin.firestore.FieldValue.serverTimestamp(),
        },
      });
    }

    // Commit in batches of BATCH_LIMIT
    for (let i = 0; i < ops.length; i += BATCH_LIMIT) {
      const batch = db.batch();
      const chunk = ops.slice(i, i + BATCH_LIMIT);
      for (const op of chunk) {
        batch.set(op.ref, op.data);
      }
      await batch.commit();
    }

    console.log(
      `Scheduled notifications for ${usersSnapshot.size} users`
    );
  });

/**
 * Runs every minute.
 * Sends FCM notifications for scheduled notifications whose time has passed.
 */
export const sendDueNotifications = functions
  .region("europe-west1")
  .pubsub.schedule("* * * * *")
  .timeZone("Europe/Paris")
  .onRun(async () => {
    const now = admin.firestore.Timestamp.now();

    const dueNotifications = await db
      .collection("scheduledNotifications")
      .where("sent", "==", false)
      .where("scheduledTime", "<=", now)
      .get();

    if (dueNotifications.empty) return;

    const updateOps: Array<{
      ref: FirebaseFirestore.DocumentReference;
      data: Record<string, unknown>;
    }> = [];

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
        } catch (error: unknown) {
          const errorCode = (error as { code?: string })?.code;
          // Clean up invalid/expired FCM tokens
          if (
            errorCode === "messaging/registration-token-not-registered" ||
            errorCode === "messaging/invalid-registration-token"
          ) {
            await db
              .collection("users")
              .doc(notif.userId)
              .update({ fcmToken: admin.firestore.FieldValue.delete() });
            console.log(
              `Removed invalid FCM token for user ${notif.userId}`
            );
          } else {
            console.error(
              `Failed to send notification to user ${notif.userId}:`,
              error
            );
          }
        }
      }

      updateOps.push({
        ref: notifDoc.ref,
        data: {
          sent: true,
          sentAt: admin.firestore.FieldValue.serverTimestamp(),
        },
      });
    }

    // Batch update sent flags
    for (let i = 0; i < updateOps.length; i += BATCH_LIMIT) {
      const batch = db.batch();
      const chunk = updateOps.slice(i, i + BATCH_LIMIT);
      for (const op of chunk) {
        batch.update(op.ref, op.data);
      }
      await batch.commit();
    }

    console.log(`Sent ${dueNotifications.size} notifications`);
  });
