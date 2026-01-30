const fs = require("fs");
const path = require("path");

const INPUT = path.join(__dirname, "../recipes_normalized_clean.json");
const OUTPUT = path.join(__dirname, "../recipes.json");

const TECHNIQUE_TITLES = {
  "NI-HERITAGE-FINISH": "North Indian Heritage Finish",
  "SI-RICE-TEMPERING": "South Indian Rice Tempering",
  "ROYAL-BIRYANI-AROMA": "Royal Biryani Aroma Finish",
  "GENTLE-CUMIN-FINISH": "Gentle Cumin Finish"
};

const recipes = JSON.parse(fs.readFileSync(INPUT, "utf-8"));

for (const recipe of recipes) {
  if (!Array.isArray(recipe.steps)) continue;

  recipe.steps = recipe.steps.map(step => {
    if (
      typeof step === "object" &&
      step.type === "technique" &&
      !step.title
    ) {
      return {
        ...step,
        title: TECHNIQUE_TITLES[step.techniqueId] || "Cooking Technique"
      };
    }
    return step;
  });
}

fs.writeFileSync(OUTPUT, JSON.stringify(recipes, null, 2));
console.log("✅ Technique titles added. Output:", OUTPUT);
