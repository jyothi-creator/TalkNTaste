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

// ---- Load normalized recipes
const dataPath = path.join(__dirname, "../recipes_normalized.json");
if (!fs.existsSync(dataPath)) {
  console.error("❌ recipes_normalized.json not found at project root");
  process.exit(1);
}

const recipes = JSON.parse(fs.readFileSync(dataPath, "utf-8"));

function isAirFryerRecipe(recipe) {
  if (recipe.cookMode === "air_fryer") return true;

  if (Array.isArray(recipe.steps)) {
    return recipe.steps.some(
      s =>
        typeof s === "string" &&
        s.toLowerCase().includes("air fryer")
    );
  }

  return false;
}

function normalizeTitle(recipe) {
  let title = recipe.title || recipe.name || "";

  if (isAirFryerRecipe(recipe) && !title.toLowerCase().startsWith("air fryer")) {
    title = `Air Fryer – ${title}`;
  }

  return title;
}

async function importRecipes() {
  const recipesRef = db
    .collection("families")
    .doc(FAMILY_ID)
    .collection("recipes");

  let count = 0;

  for (const recipe of recipes) {
    const { id, ...payload } = recipe;

    const finalTitle = normalizeTitle(recipe);

    const docId = id || recipesRef.doc().id;

    await recipesRef.doc(docId).set(
      {
        ...payload,
        title: finalTitle,
        updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      },
      { merge: false }
    );

    console.log(`📥 Imported: ${finalTitle}`);
    count++;
  }

  console.log(`✅ Imported ${count} normalized recipes`);
}

importRecipes()
  .then(() => process.exit(0))
  .catch(err => {
    console.error("❌ Import failed", err);
    process.exit(1);
  });
