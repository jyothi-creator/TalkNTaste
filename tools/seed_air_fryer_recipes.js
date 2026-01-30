const admin = require("firebase-admin");
const path = require("path");
const recipes = require("./instant_pot_recipes.json");
console.log("Recipes loaded:", recipes.length);

// 🔒 Explicit service account
const serviceAccount = require(
  path.join(
    "C:",
    "Users",
    "parup",
    "Desktop",
    "Firebase",
    "serviceAccountKey.json"
  )
);

admin.initializeApp({
  credential: admin.credential.cert(serviceAccount),
  projectId: "talkntaste-5dfb0",
});

const db = admin.firestore();
const FAMILY_ID = "jyothi_family";

/**
 * Convert title → Firestore-safe document ID
 * "Crispy Potatoes" → "crispy-potatoes"
 */
function slugify(title) {
  return title
    .toLowerCase()
    .trim()
    .replace(/[^a-z0-9\s-]/g, "")
    .replace(/\s+/g, "-");
}

async function seed() {
  const batch = db.batch();
  const baseRef = db
    .collection("families")
    .doc(FAMILY_ID)
    .collection("recipes");

  recipes.forEach((recipe) => {
    if (!recipe.title) {
      throw new Error("❌ Recipe missing required field: title");
    }

    const docId = slugify(recipe.title);
    const ref = baseRef.doc(docId);

    batch.set(ref, {
      ...recipe,
      status: "published",
      createdBy: "system",
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    });
  });

  await batch.commit();
  console.log("✅ Air Fryer recipes uploaded using title-based document IDs");
}

seed().catch(console.error);
