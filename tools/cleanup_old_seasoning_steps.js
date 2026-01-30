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

// Keywords that indicate OLD seasoning steps
const SEASONING_KEYWORDS = [
  "seasoning",
  "tadka",
  "temper",
  "flavor boost",
  "quick seasoning",
  "qs-01",
];

function isOldSeasoningStep(step) {
  if (typeof step !== "string") return false;
  const text = step.toLowerCase();
  return SEASONING_KEYWORDS.some(k => text.includes(k));
}

async function cleanupRecipes() {
  const recipesRef = db
    .collection("families")
    .doc(FAMILY_ID)
    .collection("recipes");

  const snapshot = await recipesRef.get();
  let cleaned = 0;

  for (const doc of snapshot.docs) {
    const recipe = doc.data();
    if (!Array.isArray(recipe.steps)) continue;

    const originalLength = recipe.steps.length;

    const cleanedSteps = recipe.steps.filter(step => {
      // keep technique steps
      if (typeof step === "object" && step.type === "technique") return true;

      // drop old seasoning strings
      if (isOldSeasoningStep(step)) return false;

      // keep everything else
      return true;
    });

    if (cleanedSteps.length !== originalLength) {
      await doc.ref.update({
        steps: cleanedSteps,
        updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      });

      console.log(`🧹 Cleaned seasoning steps in: ${recipe.title || doc.id}`);
      cleaned++;
    }
  }

  console.log(`✅ Cleanup complete. Updated ${cleaned} recipes.`);
}

cleanupRecipes()
  .then(() => process.exit(0))
  .catch(err => {
    console.error("❌ Cleanup failed", err);
    process.exit(1);
  });
