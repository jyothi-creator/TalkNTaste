const admin = require("firebase-admin");
const path = require("path");
const fs = require("fs");

// ---- Service account resolution (robust, Windows-safe)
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

// ---- CONFIG
const FAMILY_ID = "jyothi_family";

// ---- TECHNIQUES (Canvas-aligned)
const TECHNIQUES = [
  {
    id: "NI-HERITAGE-FINISH",
    displayName: "North Indian Heritage Finish",
    description:
      "Deep, warm, slow-cooked finishing technique used in classic North Indian dishes.",
    methods: ["stovetop", "instant_pot"],
    ingredients: [
      "1 tbsp ghee or oil",
      "1 tsp cumin seeds (jeera)",
      "1 black cardamom",
      "1 bay leaf",
      "Optional ginger or garlic",
    ],
    steps: {
      stovetop: [
        "Heat ghee or oil in a small pan.",
        "Add cumin seeds, black cardamom, and bay leaf together.",
        "Let spices sizzle until aromatic.",
        "Pour over the cooked dish and stir.",
      ],
      instant_pot: [
        "Select Sauté (Low) on the Instant Pot.",
        "Add ghee or oil, cumin seeds, black cardamom, and bay leaf.",
        "Let spices sizzle until aromatic, then press Cancel.",
        "Stir into the cooked dish.",
      ],
    },
  },

  {
    id: "SI-RICE-TEMPERING",
    displayName: "South Indian Rice Tempering",
    description:
      "Bright, nutty tempering used for South Indian rice dishes and breakfast items.",
    methods: ["stovetop", "microwave", "instant_pot"],
    ingredients: [
      "1 tbsp oil",
      "½ tsp mustard seeds",
      "1 tsp urad dal",
      "1 tsp chana dal",
      "Dried red chili",
      "Curry leaves",
      "Hing (optional)",
      "Peanuts or cashews (optional)",
    ],
    steps: {
      stovetop: [
        "Heat oil and add mustard seeds, urad dal, and chana dal together.",
        "Let mustard crackle and dals turn golden.",
        "Add red chili, curry leaves, and hing.",
        "Pour over the rice dish and mix.",
      ],
      microwave: [
        "Add all ingredients to a microwave-safe bowl.",
        "Microwave until mustard seeds crackle.",
        "Pour over the dish and mix.",
      ],
      instant_pot: [
        "Select Sauté (Low).",
        "Add oil, mustard seeds, and dals together.",
        "Let crackle and turn golden, then add remaining ingredients.",
        "Press Cancel and mix into the dish.",
      ],
    },
  },

  {
    id: "ROYAL-BIRYANI-AROMA",
    displayName: "Royal Biryani Aroma Finish",
    description:
      "Luxurious whole-spice aroma finish used in biryani and pulao.",
    methods: ["stovetop", "instant_pot"],
    ingredients: [
      "1 tbsp ghee",
      "Green cardamom",
      "Cloves",
      "Cinnamon",
      "Bay leaf",
      "Sliced onions (optional)",
      "Saffron or kewra (optional)",
    ],
    steps: {
      stovetop: [
        "Heat ghee and add whole spices together.",
        "Let spices bloom until fragrant.",
        "Add onions if using and lightly sauté.",
        "Finish the dish with this aromatic ghee.",
      ],
      instant_pot: [
        "Select Sauté (Low).",
        "Add ghee and whole spices.",
        "Let bloom until aromatic, then press Cancel.",
        "Use to finish biryani or pulao.",
      ],
    },
  },

  {
    id: "GENTLE-CUMIN-FINISH",
    displayName: "Gentle Cumin Finish",
    description:
      "Light, minimal finishing technique for delicate dishes.",
    methods: ["stovetop"],
    ingredients: [
      "1 tsp oil or ghee",
      "1 tsp cumin seeds",
      "Optional curry leaves",
    ],
    steps: {
      stovetop: [
        "Heat oil or ghee and add cumin seeds.",
        "Let seeds sizzle gently without browning.",
        "Add curry leaves if using and turn off heat.",
        "Pour over the dish.",
      ],
    },
  },
];

// ---- SEED FUNCTION
async function seedTechniques() {
  const baseRef = db
    .collection("families")
    .doc(FAMILY_ID)
    .collection("techniques");

  for (const tech of TECHNIQUES) {
    await baseRef.doc(tech.id).set(
      {
        ...tech,
        optional: true,
        scope: "family",
        category: "cooking_essentials",
        updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      },
      { merge: true }
    );

    console.log(`✅ Seeded ${tech.displayName}`);
  }
}

seedTechniques()
  .then(() => {
    console.log("🎉 Cooking Essentials techniques seeded successfully");
    process.exit(0);
  })
  .catch((err) => {
    console.error("❌ Seeding failed", err);
    process.exit(1);
  });
