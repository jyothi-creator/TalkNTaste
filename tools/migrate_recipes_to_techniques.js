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

// ---- Technique resolver
function resolveTechnique(recipeName = "") {
  const name = recipeName.toLowerCase();

  if (name.includes("rajma") || name.includes("chole") || name.includes("chenna"))
    return "NI-HERITAGE-FINISH";

  if (
    name.includes("lemon rice") ||
    name.includes("tamarind rice") ||
    name.includes("pulihora") ||
    name.includes("upma") ||
    name.includes("eggplant rice") ||
    name.includes("vegetable rice") ||
    name.includes("curd rice")
  )
    return "SI-RICE-TEMPERING";

  if (name.includes("biryani") || name.includes("pulao") || name.includes("pilaf"))
    return "ROYAL-BIRYANI-AROMA";

  if (name.includes("rasam"))
    return "GENTLE-CUMIN-FINISH";

  return null;
}

// ---- Migration
async function migrateRecipes() {
  const recipesRef = db
    .collection("families")
    .doc(FAMILY_ID)
    .collection("recipes");

  const snapshot = await recipesRef.get();
  let updated = 0;

  for (const doc of snapshot.docs) {
    const recipe = doc.data();
    const techniqueId = resolveTechnique(recipe.title || recipe.name);

    if (!techniqueId || !Array.isArray(recipe.steps)) continue;

    const alreadyMigrated = recipe.steps.some(
      (s) => s.type === "technique"
    );

    if (alreadyMigrated) continue;

    const newSteps = [
      {
        type: "technique",
        techniqueId,
        optional: true,
      },
      ...recipe.steps,
    ];

    await doc.ref.update({
      steps: newSteps,
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    });

    console.log(`✅ Migrated: ${recipe.title || doc.id}`);
    updated++;
  }

  console.log(`🎉 Migration complete. Updated ${updated} recipes.`);
}

migrateRecipes()
  .then(() => process.exit(0))
  .catch((err) => {
    console.error("❌ Migration failed", err);
    process.exit(1);
  });
