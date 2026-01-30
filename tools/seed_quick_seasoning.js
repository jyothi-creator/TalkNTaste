const admin = require("firebase-admin");
const path = require("path");

// 🔒 Explicit service account (same pattern you used successfully)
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
const TECHNIQUE_ID = "QS-01";

async function seedQS01() {
  const ref = db
    .collection("families")
    .doc(FAMILY_ID)
    .collection("techniques")
    .doc(TECHNIQUE_ID);

  await ref.set({
    id: "QS-01",
    title: "Quick Seasoning",
    type: "seasoning",
    description:
      "A fast, reusable seasoning technique used in many Indian recipes.",
    appliances: ["microwave", "instant_pot"],
    ingredients: [
      "Oil or ghee – 1 tbsp",
      "Mustard seeds – ½ tsp",
      "Cumin seeds – ½ tsp",
      "Optional: Curry leaves and/or garlic"
    ],
    methods: {
      microwave: [
        "Add oil, mustard seeds, cumin seeds, and optional curry leaves and/or garlic to a microwave-safe bowl.",
        "Microwave for 30–40 seconds until fragrant."
      ],
      instant_pot: [
        "Set Instant Pot to Sauté.",
        "Add oil, mustard seeds, cumin seeds, and optional curry leaves and/or garlic.",
        "Heat until fragrant, then turn off Sauté."
      ]
    },
    voiceHint: "Say 'How do I do quick seasoning?' if you want guidance.",
    status: "published",
    createdBy: "system",
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
    updatedAt: admin.firestore.FieldValue.serverTimestamp(),
  });

  console.log("✅ QS-01 (Quick Seasoning) created successfully");
}

seedQS01().catch(console.error);
