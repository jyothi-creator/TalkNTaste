const admin = require("firebase-admin");
const path = require("path");
const fs = require("fs");

// ---- Service account resolution
const SERVICE_KEY_PATHS = [
  path.join(__dirname, "../serviceAccountKey.json"),
  path.join(__dirname, "./serviceAccountKey.json"),
  path.join(__dirname, "../config/serviceAccountKey.json"),
];

let serviceAccountPath = null;
for (const p of SERVICE_KEY_PATHS) {
  if (fs.existsSync(p)) {
    serviceAccountPath = p;
    break;
  }
}

if (!serviceAccountPath) {
  console.error("❌ Firebase serviceAccountKey.json not found.");
  process.exit(1);
}

const serviceAccount = require(serviceAccountPath);

admin.initializeApp({
  credential: admin.credential.cert(serviceAccount),
  projectId: serviceAccount.project_id,
});

const db = admin.firestore();
const FAMILY_ID = "jyothi_family";

async function exportRecipes() {
  const recipesRef = db
    .collection("families")
    .doc(FAMILY_ID)
    .collection("recipes");

  const snapshot = await recipesRef.get();
  const recipes = [];

  snapshot.forEach(doc => {
    recipes.push({
      id: doc.id,
      ...doc.data(),
    });
  });

  const outDir = path.join(__dirname, "exports");
  if (!fs.existsSync(outDir)) fs.mkdirSync(outDir);

  const outPath = path.join(outDir, "recipes_raw.json");
  fs.writeFileSync(outPath, JSON.stringify(recipes, null, 2));

  console.log(`✅ Exported ${recipes.length} recipes to:`);
  console.log(outPath);
}

exportRecipes()
  .then(() => process.exit(0))
  .catch(err => {
    console.error("❌ Export failed", err);
    process.exit(1);
  });
