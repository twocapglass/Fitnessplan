# Recipe Library Template — How to Fill It In

Two companion files, same idea as the exercise library template:

- **`recipe_library_template.csv`** — one row per recipe (the metadata: title, meal slot, timing,
  servings, instructions).
- **`recipe_ingredients_template.csv`** — one row per ingredient *within* a recipe, referencing
  the recipe by title and the ingredient by name.

Two files instead of one because ingredients need to stay a **reusable, searchable catalog**, not
free text typed fresh into every recipe — that catalog is exactly what will power a proper
multiselect/search ingredient picker later, replacing the current single-select-dropdown-per-row
flow in the Meals tab. Reusing exact ingredient names (see the reference list below) is what makes
that catalog actually useful — every recipe that calls for "Chicken breast" should say exactly
that, not "chicken breast," "Chicken Breast," and "chicken breasts" across three different rows.

Fill both files in (Excel, Google Sheets, or a text editor all work), then tell me they're ready —
I'll read them directly from the repo. Delete the example rows (marked `EXAMPLE ROW` in the notes
column) before adding your own.

---

## `recipe_library_template.csv` columns

| Column | Required? | What goes here |
|---|---|---|
| `title` | **Required** | The recipe's name, e.g. `Salmon Traybake`. Must exactly match the `recipe_title` used for this recipe's rows in `recipe_ingredients_template.csv`. |
| `meal_slot` | **Required** | One of: `breakfast`, `lunch`, `dinner`, `snack`. |
| `cuisine_type` | Optional | Free text, e.g. `Italian`, `Mediterranean`, `British`. |
| `prep_time_minutes` / `cook_time_minutes` | Optional | Whole numbers. |
| `make_ahead_suitable` | Optional | `true` or `false`. |
| `kid_safe` | Optional | `true` or `false`. |
| `protein_source` | Optional | Free text, e.g. `salmon`, `chicken breast`, `lentils`. |
| `servings` | Optional | How many people this recipe as written feeds. **Ingredient quantities in the other file should be the total for this many servings**, not per-person. |
| `instructions` | Optional but recommended | Plain-language steps. Wrap in double quotes if it contains a comma (spreadsheet apps do this for you automatically). |
| `notes` | Optional | Anything to flag for me. Not imported as recipe data. |

Not on this list on purpose: `allergen_tags` and `calorie_estimate` — both get computed
automatically from the linked ingredients when I import, so there's nothing to fill in for either.

---

## `recipe_ingredients_template.csv` columns

| Column | Required? | What goes here |
|---|---|---|
| `recipe_title` | **Required** | Must exactly match a `title` in `recipe_library_template.csv`. |
| `ingredient_name` | **Required** | The ingredient. **Check the reference list below first** — if it already exists, use that exact spelling. If it's genuinely new, name it clearly (e.g. `Feta cheese`, not `cheese 2`). |
| `quantity` | **Required** | A number, in the ingredient's unit (grams, ml, or count — see `unit`). Total for the whole recipe, matching the `servings` count in the other file. |
| `unit` | Only for new ingredients | Leave **blank** if the ingredient already exists in the reference list below — I'll use its existing unit automatically. Only fill in (`g`, `ml`, or `count`) when introducing an ingredient that isn't in the list yet. |
| `notes` | Optional | Prep notes (`diced`, `to taste`), or anything to flag for me. |

---

## Ingredients already in the database — reuse these exact names

Check this list before typing an ingredient name. If what you need is already here, copy the
spelling exactly and leave `unit` blank.

| Category | Ingredient | Unit |
|---|---|---|
| dairy | Butter, Cheese, Greek yogurt | g |
| dairy | Milk | ml |
| grain | Bread, Brown rice, Oats, Pearl barley, Quinoa, Rice cakes, Wholewheat couscous | g |
| pantry | Baked beans, Cocoa powder, Ground flaxseed, Nut butter, Olives, Peanuts / mixed nuts, Protein powder, Walnuts | g |
| pantry | Balsamic vinegar, Olive oil | ml |
| produce | Bananas, Courgette, Cucumber, Fresh herbs, Fruit for snacks, Garlic, Leafy greens / salad mix, Lemons, Mixed berries, Mushrooms, New potatoes, Peppers, Red onion, Rocket, Spinach, Sweet potatoes, Tomatoes, incl. cherry | g |
| protein | Bacon, Chicken breast, Eggs, Lentils or beans, Prawns or white fish, Salmon, Sausages, Tofu or chickpeas, Tuna | g |
| spice | Chilli flakes, Cumin, Salt & pepper | g |

If you're not sure whether something you need is a close-enough match to one of these (e.g. "New
potatoes" vs. a recipe that really wants "roast potatoes"), just add it as a new ingredient with a
clear name and a `unit` — I'll flag it if it looks like it should have been merged with an
existing one instead.

---

## When you're done

Save both files and let me know. I'll read them directly, check for anything that looks like a
near-duplicate ingredient name or a `recipe_title`/`recipe_ingredients` mismatch, ask about
anything ambiguous, and turn the rest into a migration the same way as the first 9 recipes.
