const admin = require("firebase-admin");
const serviceAccount = require("./serviceAccountKey.json");

admin.initializeApp({
  credential: admin.credential.cert(serviceAccount),
});

const db = admin.firestore();

async function exportRecipes() {
  const snapshot = await db
    .collection("families")
    .doc("jyothi_family")
    .collection("recipes")
    .get();

  snapshot.forEach(doc => {
    console.log(`\n--- ${doc.id} ---`);
    console.log(JSON.stringify(doc.data(), null, 2));
  });

  process.exit();
}

exportRecipes();
