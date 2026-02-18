import * as functions from "firebase-functions";
import * as admin from "firebase-admin";
import Anthropic from "@anthropic-ai/sdk";

if (!admin.apps.length) {
  admin.initializeApp();
}

const db = admin.firestore();

interface Question {
  id: string;
  segmentId: string;
  questionText: string;
  correctAnswer: string;
  options: string[];
  excerpt: string;
}

/**
 * Callable Cloud Function that generates 3 comprehension questions for a segment
 * using the Claude API.
 */
export const generateQuestions = functions
  .region("europe-west1")
  .https.onCall(
  async (data: { segmentId: string }, context) => {
    // Verify authentication
    if (!context.auth) {
      throw new functions.https.HttpsError(
        "unauthenticated",
        "Authentication required"
      );
    }

    // Verify premium status
    const userDoc = await db.collection("users").doc(context.auth.uid).get();
    const user = userDoc.data();
    if (!user?.isPremium) {
      throw new functions.https.HttpsError(
        "permission-denied",
        "Premium subscription required for AI-generated questions"
      );
    }

    const { segmentId } = data;
    if (!segmentId) {
      throw new functions.https.HttpsError(
        "invalid-argument",
        "segmentId is required"
      );
    }

    // Check if questions already exist
    const existingDoc = await db.collection("questions").doc(segmentId).get();
    if (existingDoc.exists) {
      return existingDoc.data();
    }

    // Get segment text
    const segmentDoc = await db.collection("segments").doc(segmentId).get();
    if (!segmentDoc.exists) {
      throw new functions.https.HttpsError(
        "not-found",
        "Segment not found"
      );
    }

    const segmentText = segmentDoc.data()?.text;

    // Call Claude API
    const apiKey = process.env.ANTHROPIC_API_KEY;
    if (!apiKey) {
      throw new functions.https.HttpsError(
        "internal",
        "ANTHROPIC_API_KEY not configured in .env"
      );
    }

    const client = new Anthropic({ apiKey });

    const message = await client.messages.create({
      model: "claude-haiku-4-5-20251001",
      max_tokens: 1024,
      messages: [
        {
          role: "user",
          content: `Génère 3 QCM factuels (noms, lieux, événements) sur ce texte. Pour chaque question, inclus un court extrait du texte (1-2 phrases) où se trouve la réponse. Réponds uniquement en JSON :
{"questions":[{"questionText":"...","correctAnswer":"...","options":["A","B","C","D"],"excerpt":"..."}]}
Bonne réponse incluse dans options, position variée. L'extrait doit être une citation exacte du texte.

Texte :
${segmentText}`,
        },
      ],
    });

    // Parse response
    const responseText =
      message.content[0].type === "text" ? message.content[0].text : "";

    let parsedQuestions;
    try {
      parsedQuestions = JSON.parse(responseText);
    } catch {
      throw new functions.https.HttpsError(
        "internal",
        "Failed to parse AI response"
      );
    }

    // Format and save questions
    const questions: Question[] = parsedQuestions.questions.map(
      (q: { questionText: string; correctAnswer: string; options: string[]; excerpt?: string }, i: number) => ({
        id: `${segmentId}_q${i + 1}`,
        segmentId,
        questionText: q.questionText,
        correctAnswer: q.correctAnswer,
        options: q.options,
        excerpt: q.excerpt || "",
      })
    );

    await db.collection("questions").doc(segmentId).set({
      questions: questions,
    });

    return { questions };
  }
);
