const admin = require("firebase-admin");
const fs = require("fs");
const path = require("path");

// Absolute path to service key on Desktop
const serviceAccount = require(path.resolve(
  "C:/Users/parup/Desktop/Firebase/serviceAccountKey.json"
));

// Initialize Firebase Admin
admin.initializeApp({
  credential: admin.credential.cert(serviceAccount),
});

const db = admin.firestore();

// Path to recipe JSON in same folder as this script
const recipePath = path.resolve(__dirname, "tofu_bell_pepper_scramble.json");

const recipe = JSON.parse(fs.readFileSync(recipePath, "utf8"));

// Creates deterministic document ID
function slugify(title) {
  return title
    .toLowerCase()
    .replace(/[^a-z0-9]+/g, "_")
    .replace(/^_|_$/g, "");
}

const docId = slugify(recipe.title);

async function importRecipe() {
  await db
    .collection("families")
    .doc("jyothi_family")
    .collection("recipes")
    .doc(docId)
    .set(
      {
        ...recipe,
        updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      },
      { merge: true }
    );

  console.log("Recipe imported with ID:", docId);
}

importRecipe();
