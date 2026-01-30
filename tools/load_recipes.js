/**
 * Load recipes.json into Firestore
 * Premium App Execution Contract enforced
 */

const admin = require("firebase-admin");
const fs = require("fs");
const path = require("path");

/* -----------------------------
   Firebase Init
-------------------------------- */

const SERVICE_KEY_PATH = path.join(__dirname, "./serviceAccountKey.json");

if (!fs.existsSync(SERVICE_KEY_PATH)) {
  console.error("❌ serviceAccountKey.json not found");
  process.exit(1);
}

admin.initializeApp({
  credential: admin.credential.cert(require(SERVICE_KEY_PATH)),
});

const db = admin.firestore();

/* -----------------------------
   Config
-------------------------------- */

const FAMILY_ID = "jyothi_family";
const INPUT_FILE = path.join(__dirname, "../recipes.json");

/* -----------------------------
   Validation (HARD FAIL)
-------------------------------- */

function validateRecipe(recipe) {
  if (!recipe.id) {
    throw new Error("Recipe missing id");
  }

  if (!Array.isArray(recipe.steps)) {
    throw new Error(`Recipe ${recipe.id} missing steps[]`);
  }

  for (const step of recipe.steps) {
    if (typeof step !== "string") {
      throw new Error(
        `❌ INVALID STEP in ${recipe.id}. steps[] must contain STRINGS ONLY.`
      );
    }
  }

  if (recipe.technique) {
    if (
      typeof recipe.technique !== "object" ||
      !recipe.technique.id ||
      !recipe.technique.title
    ) {
      throw new Error(
        `❌ INVALID TECHNIQUE in ${recipe.id}. technique must have id + title.`
      );
    }
  }
}

/* -----------------------------
   Load Recipes
-------------------------------- */

async function loadRecipes() {
  if (!fs.existsSync(INPUT_FILE)) {
    console.error("❌ recipes.json not found at project root");
    process.exit(1);
  }

  const recipes = JSON.parse(fs.readFileSync(INPUT_FILE, "utf-8"));

  const recipesRef = db
    .collection("families")
    .doc(FAMILY_ID)
    .collection("recipes");

  let count = 0;

  for (const recipe of recipes) {
    validateRecipe(recipe);

    const { id, ...data } = recipe;

    await recipesRef.doc(id).set(
      {
        ...data,
        updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      },
      { merge: false }
    );

    console.log(`✅ Loaded: ${recipe.title}`);
    count++;
  }

  console.log(`\n🎉 DONE. ${count} recipes loaded from recipes.json`);
}

loadRecipes().catch((err) => {
  console.error("\n❌ LOAD FAILED");
  console.error(err.message);
  process.exit(1);
});
