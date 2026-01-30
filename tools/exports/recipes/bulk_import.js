const admin = require("firebase-admin");
const fs = require("fs");
const path = require("path");

// Path to service key (outside repo)
const serviceAccount = require(path.resolve(
  "C:/Users/parup/Desktop/Firebase/serviceAccountKey.json"
));

admin.initializeApp({
  credential: admin.credential.cert(serviceAccount),
});

const db = admin.firestore();

function slugify(title) {
  return title
    .toLowerCase()
    .replace(/[^a-z0-9]+/g, "_")
    .replace(/^_|_$/g, "");
}

const folderPath = __dirname;

async function importAll() {
  const files = fs.readdirSync(folderPath).filter(f => f.endsWith(".json"));

  console.log(`Found ${files.length} recipe files.\n`);

  for (const file of files) {
    try {
      const filePath = path.join(folderPath, file);
      const raw = fs.readFileSync(filePath, "utf8");
      const recipe = JSON.parse(raw);

      if (!recipe.title || !recipe.title.trim()) {
        console.log(`SKIPPED (missing title): ${file}`);
        continue;
      }

      const docId = slugify(recipe.title);
      const docRef = db
        .collection("families")
        .doc("jyothi_family")
        .collection("recipes")
        .doc(docId);

      const snap = await docRef.get();

      if (snap.exists) {
        console.log(`SKIPPED (already exists): ${recipe.title}`);
        continue;
      }

      await docRef.set({
        ...recipe,
        updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      });

      console.log(`IMPORTED: ${recipe.title} → ${docId}`);
    } catch (err) {
      console.error(`ERROR in ${file}:`, err.message);
    }
  }

  console.log("\nBulk import completed.");
}

importAll();
