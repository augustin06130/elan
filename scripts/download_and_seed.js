#!/usr/bin/env node

/**
 * Download complete books from Project Gutenberg, clean them,
 * split into ~600-word segments, and import into Firestore.
 *
 * Usage:
 *   node scripts/download_and_seed.js
 *
 * Prerequisites:
 *   - Firebase CLI logged in (`firebase login`)
 *   - Run from project root
 */

const fs = require("fs");
const path = require("path");
const https = require("https");
const http = require("http");

const PROJECT_ID = "elan-3f58c";
const SEGMENT_TARGET_WORDS = 600;
const SEGMENT_MIN_WORDS = 400;
const SEGMENT_MAX_WORDS = 800;

// ─── Book definitions ──────────────────────────────────────

const BOOKS = [
  {
    id: "colline_inspiree",
    title: "La Colline inspirée",
    author: "Maurice Barrès",
    description:
      "Récit sur la colline de Sion-Vaudémont en Lorraine, lieu de spiritualité et de mysticisme où trois frères prêtres se laissent entraîner par un illuminé.",
    genre: "Roman",
    url: "https://www.gutenberg.org/cache/epub/61527/pg61527.txt",
    // Extract only the novel text (skip Gutenberg header/footer and preface)
    startMarker: "Il est des lieux qui tirent",
    endMarker: "*** END OF THE PROJECT GUTENBERG EBOOK",
  },
  {
    id: "candide",
    title: "Candide, ou l'Optimisme",
    author: "Voltaire",
    description:
      "Conte philosophique satirique suivant les aventures de Candide, jeune homme naïf chassé du château de Thunder-ten-tronckh.",
    genre: "Conte philosophique",
    url: "https://www.gutenberg.org/cache/epub/4650/pg4650.txt",
    startMarker: "CHAPITRE I.",
    endMarker: "*** END OF THE PROJECT GUTENBERG EBOOK",
  },
  {
    id: "lettres_moulin",
    title: "Lettres de mon moulin",
    author: "Alphonse Daudet",
    description:
      "Recueil de nouvelles provençales pleines de charme, d'humour et de poésie, depuis la chèvre de Monsieur Seguin jusqu'à la mule du Pape.",
    genre: "Nouvelles",
    url: "https://www.gutenberg.org/cache/epub/36780/pg36780.txt",
    startMarker: "AVANT-PROPOS",
    endMarker: "*** END OF THE PROJECT GUTENBERG EBOOK",
  },
  {
    id: "misanthrope",
    title: "Le Misanthrope",
    author: "Molière",
    description:
      "Comédie en vers sur Alceste, homme d'une sincérité absolue, amoureux de la coquette Célimène dans une société d'hypocrites.",
    genre: "Théâtre",
    // Tome 3 des Oeuvres complètes, we extract just Le Misanthrope
    url: "https://www.gutenberg.org/cache/epub/50173/pg50173.txt",
    startMarker: "LE MISANTHROPE",
    endMarker: "FIN DU MISANTHROPE.",
    includeEndMarker: true,
  },
  {
    id: "mare_diable",
    title: "La Mare au Diable",
    author: "George Sand",
    description:
      "Roman champêtre sur Germain, un laboureur veuf qui part chercher une nouvelle épouse et découvre l'amour auprès de la jeune Marie.",
    genre: "Roman champêtre",
    url: "https://www.gutenberg.org/cache/epub/23582/pg23582.txt",
    startMarker: "L'AUTEUR AU LECTEUR",
    endMarker: "*** END OF THE PROJECT GUTENBERG EBOOK",
  },
];

// ─── HTTP helpers ──────────────────────────────────────────

function fetch(url) {
  return new Promise((resolve, reject) => {
    const client = url.startsWith("https") ? https : http;
    client.get(url, { headers: { "User-Agent": "ElanApp/1.0" } }, (res) => {
      if (res.statusCode >= 300 && res.statusCode < 400 && res.headers.location) {
        return fetch(res.headers.location).then(resolve).catch(reject);
      }
      if (res.statusCode !== 200) {
        return reject(new Error(`HTTP ${res.statusCode} for ${url}`));
      }
      const chunks = [];
      res.on("data", (chunk) => chunks.push(chunk));
      res.on("end", () => resolve(Buffer.concat(chunks).toString("utf-8")));
      res.on("error", reject);
    });
  });
}

// ─── Firebase Auth (reuse Firebase CLI token) ──────────────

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

// ─── Firestore REST helpers ────────────────────────────────

function writeDocument(accessToken, collection, docId, fields) {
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
          else
            reject(
              new Error(`Write ${collection}/${docId}: ${res.statusCode} ${data}`)
            );
        });
      }
    );
    req.on("error", reject);
    req.write(body);
    req.end();
  });
}

function deleteDocument(accessToken, collection, docId) {
  return new Promise((resolve, reject) => {
    const docPath = `projects/${PROJECT_ID}/databases/(default)/documents/${collection}/${docId}`;
    const req = https.request(
      {
        hostname: "firestore.googleapis.com",
        path: `/v1/${docPath}`,
        method: "DELETE",
        headers: {
          Authorization: `Bearer ${accessToken}`,
        },
      },
      (res) => {
        let data = "";
        res.on("data", (chunk) => (data += chunk));
        res.on("end", () => resolve());
      }
    );
    req.on("error", reject);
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

// ─── Text processing ───────────────────────────────────────

function cleanText(raw, book) {
  let text = raw;

  // Remove BOM
  text = text.replace(/^\uFEFF/, "");

  // Normalize \r\n to \n early so markers match
  text = text.replace(/\r\n/g, "\n");

  // Normalize curly/smart quotes to ASCII equivalents
  text = text.replace(/[\u2018\u2019\u02BC]/g, "'");
  text = text.replace(/[\u201C\u201D]/g, '"');

  // Extract between markers
  const startIdx = text.indexOf(book.startMarker);
  if (startIdx === -1) {
    throw new Error(
      `Start marker not found for ${book.id}: "${book.startMarker.substring(0, 40)}..."`
    );
  }
  text = text.substring(startIdx);

  const endIdx = text.indexOf(book.endMarker);
  if (endIdx !== -1) {
    text = book.includeEndMarker
      ? text.substring(0, endIdx + book.endMarker.length)
      : text.substring(0, endIdx);
  }

  // Remove page markers like [pg 123] or [Illustration: ...]
  text = text.replace(/\[(?:pg|Illustration|Note|Footnote)[^\]]*\]/gi, "");

  // Remove lines that are just page numbers
  text = text.replace(/^\s*\d+\s*$/gm, "");

  // Collapse triple+ newlines to double
  text = text.replace(/\n{3,}/g, "\n\n");

  // Trim
  text = text.trim();

  return text;
}

function splitIntoSegments(text, bookId) {
  // Split on paragraph boundaries (double newline)
  const paragraphs = text
    .split(/\n\n+/)
    .map((p) => p.replace(/\n/g, " ").trim())
    .filter((p) => p.length > 0);

  const segments = [];
  let currentSegment = [];
  let currentWordCount = 0;

  for (let i = 0; i < paragraphs.length; i++) {
    const para = paragraphs[i];
    const paraWords = para.split(/\s+/).length;

    // If adding this paragraph would exceed max, and we already have enough
    if (
      currentWordCount + paraWords > SEGMENT_MAX_WORDS &&
      currentWordCount >= SEGMENT_MIN_WORDS
    ) {
      segments.push(currentSegment.join("\n\n"));
      currentSegment = [para];
      currentWordCount = paraWords;
    } else {
      currentSegment.push(para);
      currentWordCount += paraWords;
    }

    // If we've reached a good size, check if next paragraph would push us over
    if (currentWordCount >= SEGMENT_TARGET_WORDS) {
      const nextPara = paragraphs[i + 1];
      const nextWords = nextPara ? nextPara.split(/\s+/).length : 0;

      if (
        currentWordCount >= SEGMENT_MIN_WORDS &&
        (currentWordCount + nextWords > SEGMENT_MAX_WORDS || !nextPara)
      ) {
        segments.push(currentSegment.join("\n\n"));
        currentSegment = [];
        currentWordCount = 0;
      }
    }
  }

  // Remaining text
  if (currentSegment.length > 0) {
    const remaining = currentSegment.join("\n\n");
    // If very short, merge with last segment
    if (
      currentWordCount < SEGMENT_MIN_WORDS / 2 &&
      segments.length > 0
    ) {
      segments[segments.length - 1] += "\n\n" + remaining;
    } else {
      segments.push(remaining);
    }
  }

  return segments;
}

// ─── Main ──────────────────────────────────────────────────

async function main() {
  console.log("=== Élan - Complete Book Import ===\n");

  // Authenticate
  console.log("Authenticating with Firebase...");
  const refreshToken = getRefreshToken();
  const accessToken = await getAccessToken(refreshToken);
  console.log("Authenticated.\n");

  const allStats = [];

  for (const book of BOOKS) {
    console.log(`\n── ${book.title} (${book.author}) ──`);

    // 1. Download
    process.stdout.write("  Downloading... ");
    const raw = await fetch(book.url);
    console.log(`${raw.length} bytes`);

    // 2. Clean
    process.stdout.write("  Cleaning text... ");
    const cleaned = cleanText(raw, book);
    const totalWords = cleaned.split(/\s+/).length;
    console.log(`${totalWords} words`);

    // 3. Segment
    process.stdout.write("  Splitting into segments... ");
    const segments = splitIntoSegments(cleaned, book.id);
    console.log(`${segments.length} segments`);

    // Log segment sizes
    const sizes = segments.map((s) => s.split(/\s+/).length);
    const avg = Math.round(sizes.reduce((a, b) => a + b, 0) / sizes.length);
    const min = Math.min(...sizes);
    const max = Math.max(...sizes);
    console.log(`  Word counts: avg=${avg}, min=${min}, max=${max}`);

    // 4. Upload book doc
    process.stdout.write("  Uploading book... ");
    await writeDocument(accessToken, "books", book.id, {
      title: book.title,
      author: book.author,
      description: book.description,
      genre: book.genre,
      segmentCount: segments.length,
    });
    console.log("OK");

    // 5. Upload segments
    process.stdout.write(`  Uploading ${segments.length} segments... `);
    for (let i = 0; i < segments.length; i++) {
      const segmentId = `${book.id}_seg${i}`;
      await writeDocument(accessToken, "segments", segmentId, {
        bookId: book.id,
        segmentIndex: i,
        text: segments[i],
      });
      if ((i + 1) % 10 === 0) process.stdout.write(`${i + 1}..`);
    }
    console.log(" OK");

    allStats.push({
      title: book.title,
      totalWords,
      segments: segments.length,
      avgWords: avg,
    });
  }

  // Delete old "petit_prince" data and old 3-segment question sets from previous seed
  console.log("\n  Cleaning up old data...");
  for (let i = 0; i < 3; i++) {
    await deleteDocument(accessToken, "segments", `petit_prince_seg${i}`).catch(() => {});
    await deleteDocument(accessToken, "questions", `petit_prince_seg${i}`).catch(() => {});
  }
  await deleteDocument(accessToken, "books", "petit_prince").catch(() => {});
  // Clean old 3-segment question sets for books that now have many more segments
  const oldBookIds = ["colline_inspiree", "lettres_moulin", "misanthrope", "mare_diable"];
  for (const bookId of oldBookIds) {
    for (let i = 0; i < 3; i++) {
      await deleteDocument(accessToken, "questions", `${bookId}_seg${i}`).catch(() => {});
    }
  }
  console.log("  Old data cleaned.");

  // Summary
  console.log("\n\n=== Import Summary ===\n");
  console.log(
    "Book".padEnd(30) +
      "Words".padStart(8) +
      "Segments".padStart(10) +
      "Avg/seg".padStart(10)
  );
  console.log("-".repeat(58));
  let totalSegments = 0;
  for (const s of allStats) {
    console.log(
      s.title.padEnd(30) +
        s.totalWords.toString().padStart(8) +
        s.segments.toString().padStart(10) +
        s.avgWords.toString().padStart(10)
    );
    totalSegments += s.segments;
  }
  console.log("-".repeat(58));
  console.log(`Total segments: ${totalSegments}`);
  console.log(
    `\nQuestions NOT generated yet. Run question generation separately.`
  );
  console.log("Done!");
}

main().catch((err) => {
  console.error("\nFATAL:", err.message);
  process.exit(1);
});
