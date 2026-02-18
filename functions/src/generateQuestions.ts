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
}

/**
 * Callable Cloud Function that generates 3 comprehension questions for a segment
 * using the Claude API.
 */
export const generateQuestions = functions.https.onCall(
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
    const apiKey = functions.config().anthropic?.api_key;
    if (!apiKey) {
      throw new functions.https.HttpsError(
        "internal",
        "Anthropic API key not configured"
      );
    }

    const client = new Anthropic({ apiKey });

    const message = await client.messages.create({
      model: "claude-sonnet-4-20250514",
      max_tokens: 1024,
      messages: [
        {
          role: "user",
          content: `Tu es un professeur de littérature française. À partir du texte suivant, génère exactement 3 questions de compréhension factuelle (QCM).

Chaque question doit :
- Porter sur des faits explicites du texte (noms, lieux, événements, détails)
- Avoir exactement 4 options de réponse
- Avoir une seule bonne réponse
- Ne PAS demander d'interprétation ou d'opinion

Réponds UNIQUEMENT en JSON valide avec ce format exact :
{
  "questions": [
    {
      "questionText": "La question...",
      "correctAnswer": "La bonne réponse",
      "options": ["Option A", "Option B", "Option C", "Option D"]
    }
  ]
}

La bonne réponse DOIT être incluse dans les options.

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
      (q: { questionText: string; correctAnswer: string; options: string[] }, i: number) => ({
        id: `${segmentId}_q${i + 1}`,
        segmentId,
        questionText: q.questionText,
        correctAnswer: q.correctAnswer,
        options: q.options,
      })
    );

    await db.collection("questions").doc(segmentId).set({
      questions: questions,
    });

    return { questions };
  }
);
