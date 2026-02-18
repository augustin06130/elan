#!/usr/bin/env node

/**
 * Import seed data into Firestore using Firebase CLI credentials.
 *
 * Prerequisites:
 *   - Firebase CLI installed and logged in (`firebase login`)
 *   - Run `dart run scripts/seed_firestore.dart` first to generate seed_data.json
 *
 * Usage:
 *   node scripts/import_to_firestore.js
 */

const fs = require("fs");
const path = require("path");
const https = require("https");

const PROJECT_ID = "elan-3f58c";

// Read Firebase CLI refresh token
function getRefreshToken() {
  const configPath = path.join(
    process.env.HOME,
    ".config/configstore/firebase-tools.json"
  );
  const config = JSON.parse(fs.readFileSync(configPath, "utf8"));
  return config.tokens.refresh_token;
}

// Exchange refresh token for access token
function getAccessToken(refreshToken) {
  return new Promise((resolve, reject) => {
    const data = new URLSearchParams({
      grant_type: "refresh_token",
      refresh_token: refreshToken,
      client_id: "563584335869-fgrhgmd47bqnekij5i8b5pr03ho849e6.apps.googleusercontent.com",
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
          if (res.statusCode === 200) {
            resolve(JSON.parse(body).access_token);
          } else {
            reject(new Error(`Token exchange failed: ${body}`));
          }
        });
      }
    );
    req.on("error", reject);
    req.write(data);
    req.end();
  });
}

// Write a single document to Firestore via REST API
function writeDocument(accessToken, collection, docId, fields) {
  return new Promise((resolve, reject) => {
    const firestoreFields = convertToFirestoreValue(fields);
    const body = JSON.stringify({ fields: firestoreFields });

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
          if (res.statusCode === 200) {
            resolve();
          } else {
            reject(
              new Error(
                `Failed to write ${collection}/${docId}: ${res.statusCode} ${data}`
              )
            );
          }
        });
      }
    );
    req.on("error", reject);
    req.write(body);
    req.end();
  });
}

// Convert JS value to Firestore REST API value format
function convertToFirestoreValue(obj) {
  const result = {};
  for (const [key, value] of Object.entries(obj)) {
    result[key] = toFirestoreValue(value);
  }
  return result;
}

function toFirestoreValue(value) {
  if (value === null || value === undefined) {
    return { nullValue: null };
  }
  if (typeof value === "string") {
    return { stringValue: value };
  }
  if (typeof value === "number") {
    if (Number.isInteger(value)) {
      return { integerValue: value.toString() };
    }
    return { doubleValue: value };
  }
  if (typeof value === "boolean") {
    return { booleanValue: value };
  }
  if (Array.isArray(value)) {
    return {
      arrayValue: {
        values: value.map(toFirestoreValue),
      },
    };
  }
  if (typeof value === "object") {
    return {
      mapValue: {
        fields: convertToFirestoreValue(value),
      },
    };
  }
  return { stringValue: String(value) };
}

async function importData() {
  const dataPath = path.join(__dirname, "seed_data.json");

  if (!fs.existsSync(dataPath)) {
    console.error(
      "seed_data.json not found. Run `dart run scripts/seed_firestore.dart` first."
    );
    process.exit(1);
  }

  const data = JSON.parse(fs.readFileSync(dataPath, "utf8"));

  console.log("Authenticating with Firebase...");
  const refreshToken = getRefreshToken();
  const accessToken = await getAccessToken(refreshToken);
  console.log("Authenticated.\n");

  console.log(`Importing to project: ${PROJECT_ID}\n`);

  // Import books
  let count = 0;
  for (const [id, doc] of Object.entries(data.books)) {
    await writeDocument(accessToken, "books", id, doc);
    count++;
  }
  console.log(`  Books imported: ${count}`);

  // Import segments
  count = 0;
  for (const [id, doc] of Object.entries(data.segments)) {
    await writeDocument(accessToken, "segments", id, doc);
    count++;
  }
  console.log(`  Segments imported: ${count}`);

  // Import questions
  count = 0;
  for (const [id, doc] of Object.entries(data.questions)) {
    await writeDocument(accessToken, "questions", id, doc);
    count++;
  }
  console.log(`  Question sets imported: ${count}`);

  console.log("\nImport complete!");
}

importData()
  .then(() => process.exit(0))
  .catch((err) => {
    console.error("Import failed:", err.message);
    process.exit(1);
  });
