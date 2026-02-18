#!/usr/bin/env node

/**
 * Batch-generate comprehension questions for all segments using Claude API.
 * Uploads results directly to Firestore.
 *
 * Usage:
 *   ANTHROPIC_API_KEY=sk-ant-... node scripts/generate_questions.js
 *
 * Options:
 *   --book <bookId>    Only generate for a specific book
 *   --dry-run          Preview without uploading to Firestore
 *   --skip-existing    Skip segments that already have questions (default: true)
 *   --concurrency <n>  Number of parallel API calls (default: 3)
 */

const fs = require("fs");
const path = require("path");
const https = require("https");

const PROJECT_ID = "elan-3f58c";
const ANTHROPIC_API_KEY = process.env.ANTHROPIC_API_KEY;

// Parse CLI args
const args = process.argv.slice(2);
const bookFilter = args.includes("--book")
  ? args[args.indexOf("--book") + 1]
  : null;
const dryRun = args.includes("--dry-run");
const skipExisting = !args.includes("--no-skip-existing");
const concurrency = args.includes("--concurrency")
  ? parseInt(args[args.indexOf("--concurrency") + 1], 10)
  : 3;

if (!ANTHROPIC_API_KEY) {
  console.error("Error: ANTHROPIC_API_KEY environment variable is required.");
  console.error(
    "Usage: ANTHROPIC_API_KEY=sk-ant-... node scripts/generate_questions.js"
  );
  process.exit(1);
}

// ─── Firebase Auth ─────────────────────────────────────────

function getRefreshToken() {
  const configPath = path.join(
    process.env.HOME,
    ".config/configstore/firebase-tools.json"
  );
  const config = JSON.parse(fs.readFileSync(configPath, "utf8"));
  return config.tokens.refresh_token;
}

function getAccessToken(refreshToken) {
  return new Promise((resolve, reject) => {
    const data = new URLSearchParams({
      grant_type: "refresh_token",
      refresh_token: refreshToken,
      client_id:
        "563584335869-fgrhgmd47bqnekij5i8b5pr03ho849e6.apps.googleusercontent.com",
      client_secret: "j9iVZfS8kkCEFUPaAeJV0sAi",
    }).toString();

    const req = https.request(
      {
        hostname: "oauth2.googleapis.com",
        path: "/token",
        method: "POST",
        headers: {
          "Content-Type": "application/x-www-form-urlencoded",
          "Content-Length": Buffer.byteLength(data),
        },
      },
      (res) => {
        let body = "";
        res.on("data", (chunk) => (body += chunk));
        res.on("end", () => {
          if (res.statusCode === 200) resolve(JSON.parse(body).access_token);
          else reject(new Error(`Token exchange failed: ${body}`));
        });
      }
    );
    req.on("error", reject);
    req.write(data);
    req.end();
  });
}

// ─── Firestore REST helpers ────────────────────────────────

function firestoreGet(accessToken, docPath) {
  return new Promise((resolve, reject) => {
    const fullPath = `projects/${PROJECT_ID}/databases/(default)/documents/${docPath}`;
    const req = https.request(
      {
        hostname: "firestore.googleapis.com",
        path: `/v1/${fullPath}`,
        method: "GET",
        headers: { Authorization: `Bearer ${accessToken}` },
      },
      (res) => {
        let data = "";
        res.on("data", (chunk) => (data += chunk));
        res.on("end", () => {
          if (res.statusCode === 200) resolve(JSON.parse(data));
          else if (res.statusCode === 404) resolve(null);
          else reject(new Error(`GET ${docPath}: ${res.statusCode} ${data}`));
        });
      }
    );
    req.on("error", reject);
    req.end();
  });
}

function firestoreList(accessToken, collection, pageSize = 300, pageToken = null) {
  return new Promise((resolve, reject) => {
    const fullPath = `projects/${PROJECT_ID}/databases/(default)/documents/${collection}`;
    let queryStr = `?pageSize=${pageSize}`;
    if (pageToken) queryStr += `&pageToken=${pageToken}`;

    const req = https.request(
      {
        hostname: "firestore.googleapis.com",
        path: `/v1/${fullPath}${queryStr}`,
        method: "GET",
        headers: { Authorization: `Bearer ${accessToken}` },
      },
      (res) => {
        let data = "";
        res.on("data", (chunk) => (data += chunk));
        res.on("end", () => {
          if (res.statusCode === 200) resolve(JSON.parse(data));
          else reject(new Error(`LIST ${collection}: ${res.statusCode} ${data}`));
        });
      }
    );
    req.on("error", reject);
    req.end();
  });
}

function firestoreWrite(accessToken, collection, docId, fields) {
  return new Promise((resolve, reject) => {
    const body = JSON.stringify({ fields: convertToFirestoreValue(fields) });
    const docPath = `projects/${PROJECT_ID}/databases/(default)/documents/${collection}/${docId}`;
    const req = https.request(
      {
        hostname: "firestore.googleapis.com",
        path: `/v1/${docPath}`,
        method: "PATCH",
        headers: {
          Authorization: `Bearer ${accessToken}`,
          "Content-Type": "application/json",
          "Content-Length": Buffer.byteLength(body),
        },
      },
      (res) => {
        let data = "";
        res.on("data", (chunk) => (data += chunk));
        res.on("end", () => {
          if (res.statusCode === 200) resolve();
          else reject(new Error(`WRITE ${collection}/${docId}: ${res.statusCode} ${data}`));
        });
      }
    );
    req.on("error", reject);
    req.write(body);
    req.end();
  });
}

function convertToFirestoreValue(obj) {
  const result = {};
  for (const [key, value] of Object.entries(obj)) {
    result[key] = toFirestoreValue(value);
  }
  return result;
}

function toFirestoreValue(value) {
  if (value === null || value === undefined) return { nullValue: null };
  if (typeof value === "string") return { stringValue: value };
  if (typeof value === "number") {
    return Number.isInteger(value)
      ? { integerValue: value.toString() }
      : { doubleValue: value };
  }
  if (typeof value === "boolean") return { booleanValue: value };
  if (Array.isArray(value))
    return { arrayValue: { values: value.map(toFirestoreValue) } };
  if (typeof value === "object")
    return { mapValue: { fields: convertToFirestoreValue(value) } };
  return { stringValue: String(value) };
}

function parseFirestoreValue(val) {
  if (val.stringValue !== undefined) return val.stringValue;
  if (val.integerValue !== undefined) return parseInt(val.integerValue, 10);
  if (val.doubleValue !== undefined) return val.doubleValue;
  if (val.booleanValue !== undefined) return val.booleanValue;
  if (val.nullValue !== undefined) return null;
  if (val.arrayValue) return (val.arrayValue.values || []).map(parseFirestoreValue);
  if (val.mapValue) {
    const obj = {};
    for (const [k, v] of Object.entries(val.mapValue.fields || {})) {
      obj[k] = parseFirestoreValue(v);
    }
    return obj;
  }
  return null;
}

// ─── Claude API ────────────────────────────────────────────

function callClaude(segmentText) {
  return new Promise((resolve, reject) => {
    const body = JSON.stringify({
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

    const req = https.request(
      {
        hostname: "api.anthropic.com",
        path: "/v1/messages",
        method: "POST",
        headers: {
          "Content-Type": "application/json",
          "x-api-key": ANTHROPIC_API_KEY,
          "anthropic-version": "2023-06-01",
          "Content-Length": Buffer.byteLength(body),
        },
      },
      (res) => {
        let data = "";
        res.on("data", (chunk) => (data += chunk));
        res.on("end", () => {
          if (res.statusCode === 200) {
            try {
              const response = JSON.parse(data);
              const text = response.content[0].text;
              // Extract JSON from response (handle potential markdown wrapping)
              const jsonMatch = text.match(/\{[\s\S]*\}/);
              if (jsonMatch) {
                resolve(JSON.parse(jsonMatch[0]));
              } else {
                reject(new Error(`No JSON found in response: ${text.substring(0, 200)}`));
              }
            } catch (e) {
              reject(new Error(`Parse error: ${e.message}`));
            }
          } else if (res.statusCode === 429) {
            // Rate limited - resolve with null to retry
            resolve(null);
          } else {
            reject(new Error(`Claude API ${res.statusCode}: ${data.substring(0, 300)}`));
          }
        });
      }
    );
    req.on("error", reject);
    req.write(body);
    req.end();
  });
}

// ─── Batch processing ──────────────────────────────────────

function sleep(ms) {
  return new Promise((r) => setTimeout(r, ms));
}

async function processSegment(accessToken, segmentId, segmentText, index, total) {
  const prefix = `  [${index + 1}/${total}] ${segmentId}`;

  // Check existing
  if (skipExisting) {
    const existing = await firestoreGet(accessToken, `questions/${segmentId}`);
    if (existing) {
      console.log(`${prefix} — already has questions, skipping`);
      return { status: "skipped" };
    }
  }

  // Call Claude with retry
  let attempts = 0;
  let result = null;
  while (attempts < 3) {
    attempts++;
    try {
      result = await callClaude(segmentText);
      if (result === null) {
        // Rate limited
        const waitTime = Math.pow(2, attempts) * 5000;
        console.log(`${prefix} — rate limited, waiting ${waitTime / 1000}s...`);
        await sleep(waitTime);
        continue;
      }
      break;
    } catch (err) {
      if (attempts < 3) {
        console.log(`${prefix} — error (attempt ${attempts}): ${err.message}, retrying...`);
        await sleep(2000 * attempts);
      } else {
        console.error(`${prefix} — FAILED after 3 attempts: ${err.message}`);
        return { status: "failed", error: err.message };
      }
    }
  }

  if (!result || !result.questions || result.questions.length !== 3) {
    console.error(`${prefix} — invalid response format`);
    return { status: "failed", error: "Invalid response format" };
  }

  // Validate questions
  const questions = result.questions.map((q, i) => ({
    id: `${segmentId}_q${i}`,
    segmentId,
    questionText: q.questionText,
    correctAnswer: q.correctAnswer,
    options: q.options,
    excerpt: q.excerpt || "",
  }));

  // Check correctAnswer is in options
  for (const q of questions) {
    if (!q.options.includes(q.correctAnswer)) {
      q.options[0] = q.correctAnswer; // Fix it
    }
  }

  if (dryRun) {
    console.log(`${prefix} — generated (dry-run):`);
    for (const q of questions) {
      console.log(`    Q: ${q.questionText}`);
      console.log(`    A: ${q.correctAnswer}`);
    }
    return { status: "generated" };
  }

  // Upload to Firestore
  await firestoreWrite(accessToken, "questions", segmentId, { questions });
  console.log(`${prefix} — OK`);
  return { status: "generated" };
}

async function main() {
  console.log("=== Élan - Question Generation ===\n");
  if (dryRun) console.log("** DRY RUN MODE — no data will be written **\n");
  if (bookFilter) console.log(`Filtering: book=${bookFilter}\n`);

  // Auth
  console.log("Authenticating...");
  const refreshToken = getRefreshToken();
  const accessToken = await getAccessToken(refreshToken);
  console.log("Authenticated.\n");

  // Fetch all segments
  console.log("Fetching segments from Firestore...");
  let allSegments = [];
  let pageToken = null;
  do {
    const page = await firestoreList(accessToken, "segments", 300, pageToken);
    if (page.documents) {
      for (const doc of page.documents) {
        const docId = doc.name.split("/").pop();
        const bookId = parseFirestoreValue(doc.fields.bookId);
        const segmentIndex = parseFirestoreValue(doc.fields.segmentIndex);
        const text = parseFirestoreValue(doc.fields.text);
        if (!bookFilter || bookId === bookFilter) {
          allSegments.push({ id: docId, bookId, segmentIndex, text });
        }
      }
    }
    pageToken = page.nextPageToken;
  } while (pageToken);

  // Sort by bookId then segmentIndex
  allSegments.sort((a, b) => {
    if (a.bookId !== b.bookId) return a.bookId.localeCompare(b.bookId);
    return a.segmentIndex - b.segmentIndex;
  });

  console.log(`Found ${allSegments.length} segments to process.\n`);

  // Process in batches with concurrency control
  const stats = { generated: 0, skipped: 0, failed: 0 };
  const startTime = Date.now();

  for (let i = 0; i < allSegments.length; i += concurrency) {
    const batch = allSegments.slice(i, i + concurrency);
    const results = await Promise.all(
      batch.map((seg, j) =>
        processSegment(accessToken, seg.id, seg.text, i + j, allSegments.length)
      )
    );

    for (const r of results) {
      stats[r.status] = (stats[r.status] || 0) + 1;
    }

    // Rate limiting: pause between batches
    if (i + concurrency < allSegments.length) {
      await sleep(1000);
    }
  }

  const elapsed = Math.round((Date.now() - startTime) / 1000);
  console.log(`\n=== Done in ${elapsed}s ===`);
  console.log(`  Generated: ${stats.generated}`);
  console.log(`  Skipped:   ${stats.skipped}`);
  console.log(`  Failed:    ${stats.failed}`);
}

main().catch((err) => {
  console.error("\nFATAL:", err.message);
  process.exit(1);
});
