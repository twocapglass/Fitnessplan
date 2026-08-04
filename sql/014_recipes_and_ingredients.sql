-- Stage 3 (Feature_Roadmap.md): Recipe System Core.
-- Three tables, same design principle as Stage 2's exercises: ingredients is
-- a REUSABLE, searchable catalog (this is what makes a multiselect/search
-- ingredient picker possible later -- Chris flagged the current single-select
-- per-row dropdown in the Meals tab as cumbersome, and free-text ingredients
-- can't be searched/multiselected, only a proper catalog can); recipes holds
-- per-recipe metadata; recipe_ingredients is the structured (not blob) list
-- the roadmap already called for, linking the two with a quantity.

create table if not exists ingredients (
  id                 uuid primary key default gen_random_uuid(),
  household_id       uuid references households(id) on delete cascade, -- null = system-seeded/global, same reasoning as exercises.household_id
  name               text not null,
  category           text, -- produce / protein / dairy / grain / pantry / spice / other -- free text, no fixed list yet
  default_unit       text not null default 'g' check (default_unit in ('g', 'ml', 'count')),
  calories_per_unit  numeric, -- kcal per default_unit (e.g. per gram)
  allergen_tags      text[] not null default '{}',
  visibility         text not null default 'community' check (visibility in ('private', 'household', 'community')),
  source             text not null default 'user' check (source in ('system-seeded', 'user', 'community')),
  created_by         uuid references auth.users(id),
  created_at         timestamptz not null default now(),
  updated_at         timestamptz not null default now()
);

create index if not exists ingredients_household_idx on ingredients (household_id);
create index if not exists ingredients_name_idx on ingredients (name);

create table if not exists recipes (
  id                    uuid primary key default gen_random_uuid(),
  household_id          uuid references households(id) on delete cascade, -- null = system-seeded/global
  title                 text not null,
  meal_slot             text check (meal_slot in ('breakfast', 'lunch', 'dinner', 'snack')),
  cuisine_type          text,
  prep_time_minutes     int,
  cook_time_minutes     int,
  make_ahead_suitable   boolean,
  kid_safe              boolean,
  allergen_tags         text[] not null default '{}',
  protein_source        text,
  instructions          text,
  servings              int,
  calorie_estimate      int,
  visibility            text not null default 'community' check (visibility in ('private', 'household', 'community')),
  source                text not null default 'user' check (source in ('system-seeded', 'user', 'community')),
  parent_recipe_id      uuid references recipes(id),
  created_by            uuid references auth.users(id),
  created_at            timestamptz not null default now(),
  updated_at            timestamptz not null default now()
);

create index if not exists recipes_household_idx on recipes (household_id);
create index if not exists recipes_meal_slot_idx on recipes (meal_slot);

create table if not exists recipe_ingredients (
  id             uuid primary key default gen_random_uuid(),
  recipe_id      uuid not null references recipes(id) on delete cascade,
  ingredient_id  uuid not null references ingredients(id),
  quantity       numeric not null, -- amount in the ingredient's default_unit
  display_order  int not null default 0,
  notes          text, -- e.g. "2 eggs", "to taste", "diced"
  created_at     timestamptz not null default now()
);

create index if not exists recipe_ingredients_recipe_idx on recipe_ingredients (recipe_id);
create index if not exists recipe_ingredients_ingredient_idx on recipe_ingredients (ingredient_id);

alter table ingredients enable row level security;
alter table recipes enable row level security;
alter table recipe_ingredients enable row level security;

-- Same read/write pattern as exercises: system-seeded/global rows (household_id
-- null) readable by everyone; household-private rows only to that household's
-- approved members; writes only ever to your own household's rows.
create policy "read" on ingredients for select to authenticated
  using (household_id is null or household_id in (select household_id from household_members where user_id = auth.uid() and status = 'approved'));
create policy "insert own household" on ingredients for insert to authenticated
  with check (household_id in (select household_id from household_members where user_id = auth.uid() and status = 'approved'));
create policy "update own household" on ingredients for update to authenticated
  using (household_id in (select household_id from household_members where user_id = auth.uid() and status = 'approved'))
  with check (household_id in (select household_id from household_members where user_id = auth.uid() and status = 'approved'));
create policy "delete own household" on ingredients for delete to authenticated
  using (household_id in (select household_id from household_members where user_id = auth.uid() and status = 'approved'));

create policy "read" on recipes for select to authenticated
  using (household_id is null or household_id in (select household_id from household_members where user_id = auth.uid() and status = 'approved'));
create policy "insert own household" on recipes for insert to authenticated
  with check (household_id in (select household_id from household_members where user_id = auth.uid() and status = 'approved'));
create policy "update own household" on recipes for update to authenticated
  using (household_id in (select household_id from household_members where user_id = auth.uid() and status = 'approved'))
  with check (household_id in (select household_id from household_members where user_id = auth.uid() and status = 'approved'));
create policy "delete own household" on recipes for delete to authenticated
  using (household_id in (select household_id from household_members where user_id = auth.uid() and status = 'approved'));

-- recipe_ingredients has no household_id of its own -- visibility/write access
-- follows the parent recipe.
create policy "read" on recipe_ingredients for select to authenticated
  using (recipe_id in (
    select id from recipes
    where household_id is null or household_id in (select household_id from household_members where user_id = auth.uid() and status = 'approved')
  ));
create policy "insert via own recipe" on recipe_ingredients for insert to authenticated
  with check (recipe_id in (
    select id from recipes where household_id in (select household_id from household_members where user_id = auth.uid() and status = 'approved')
  ));
create policy "update via own recipe" on recipe_ingredients for update to authenticated
  using (recipe_id in (
    select id from recipes where household_id in (select household_id from household_members where user_id = auth.uid() and status = 'approved')
  ))
  with check (recipe_id in (
    select id from recipes where household_id in (select household_id from household_members where user_id = auth.uid() and status = 'approved')
  ));
create policy "delete via own recipe" on recipe_ingredients for delete to authenticated
  using (recipe_id in (
    select id from recipes where household_id in (select household_id from household_members where user_id = auth.uid() and status = 'approved')
  ));

-- ---------------------------------------------------------------------------
-- Seed: ported from the FOOD_INFO / RECIPES constants already hardcoded in
-- index.html's compiled app source (the same "hardcoded, needs to become
-- data" situation plan_blocks was in before Stage 0.3, and exercises were in
-- before this stage). FOOD_INFO gives [reference_grams, reference_kcal] per
-- standard portion; calories_per_unit here is kcal per gram, computed from
-- that ratio so the intrinsic per-gram rate is stored once, independent of
-- any single recipe's serving size.
--
-- Only the breakfast recipes are seeded here -- they map cleanly 1:1 onto
-- FOOD_INFO ingredient names. The dinner "recipes" in the hardcoded data are
-- mostly flexible templates with built-in alternatives ("Chicken or tuna",
-- "Lentils or tofu") or non-ingredient placeholders (Treat, Ate out, Soup) --
-- forcing those into single fixed ingredient lists would misrepresent them,
-- so they're deliberately left for Chris to redo properly via the recipe
-- template instead of a mechanical port.
with food(name, category, default_unit, ref_grams, ref_kcal) as (
  values
    ('Bananas', 'produce', 'g', 120, 107), ('Mixed berries', 'produce', 'g', 100, 45),
    ('Leafy greens / salad mix', 'produce', 'g', 150, 30), ('Tomatoes, incl. cherry', 'produce', 'g', 100, 18),
    ('Cucumber', 'produce', 'g', 100, 15), ('Peppers', 'produce', 'g', 120, 38),
    ('Courgette', 'produce', 'g', 150, 26), ('Red onion', 'produce', 'g', 60, 25),
    ('Spinach', 'produce', 'g', 150, 35), ('Mushrooms', 'produce', 'g', 120, 26),
    ('Rocket', 'produce', 'g', 80, 20), ('Lemons', 'produce', 'g', 20, 6),
    ('Sweet potatoes', 'produce', 'g', 200, 180), ('New potatoes', 'produce', 'g', 200, 174),
    ('Fruit for snacks', 'produce', 'g', 150, 80),
    ('Chicken breast', 'protein', 'g', 180, 297), ('Salmon', 'protein', 'g', 170, 350),
    ('Tuna', 'protein', 'g', 150, 165), ('Prawns or white fish', 'protein', 'g', 180, 178),
    ('Eggs', 'protein', 'g', 110, 143), ('Greek yogurt', 'dairy', 'g', 150, 130),
    ('Lentils or beans', 'protein', 'g', 200, 232), ('Tofu or chickpeas', 'protein', 'g', 180, 220),
    ('Oats', 'grain', 'g', 60, 228), ('Protein powder', 'pantry', 'g', 30, 120),
    ('Milk', 'dairy', 'ml', 250, 128), ('Ground flaxseed', 'pantry', 'g', 10, 55),
    ('Cocoa powder', 'pantry', 'g', 10, 23), ('Walnuts', 'pantry', 'g', 20, 131),
    ('Peanuts / mixed nuts', 'pantry', 'g', 30, 180), ('Quinoa', 'grain', 'g', 180, 216),
    ('Brown rice', 'grain', 'g', 180, 200), ('Wholewheat couscous', 'grain', 'g', 180, 200),
    ('Pearl barley', 'grain', 'g', 180, 220), ('Rice cakes', 'grain', 'g', 25, 95),
    ('Nut butter', 'pantry', 'g', 20, 120), ('Olive oil', 'pantry', 'ml', 10, 88),
    ('Olives', 'pantry', 'g', 30, 45), ('Balsamic vinegar', 'pantry', 'ml', 10, 9),
    ('Garlic', 'produce', 'g', 5, 7), ('Fresh herbs', 'produce', 'g', 5, 1),
    ('Chilli flakes', 'spice', 'g', 2, 6), ('Cumin', 'spice', 'g', 2, 7),
    ('Salt & pepper', 'spice', 'g', 0, 0),
    ('Bread', 'grain', 'g', 80, 200), ('Butter', 'dairy', 'g', 10, 74),
    ('Cheese', 'dairy', 'g', 30, 120), ('Bacon', 'protein', 'g', 60, 180),
    ('Sausages', 'protein', 'g', 100, 290), ('Baked beans', 'pantry', 'g', 200, 156)
)
insert into ingredients (name, category, default_unit, calories_per_unit, source, visibility)
select name, category, default_unit, round(ref_kcal::numeric / nullif(ref_grams, 0), 4), 'system-seeded', 'community'
from food;

-- Breakfast recipes -- each maps directly onto the ingredient names just seeded.
with recipe_defs(title, servings, ingredients_json) as (
  values
    ('Oats + banana + milk', 1, '[["Oats",60],["Bananas",120],["Milk",250],["Protein powder",30]]'::jsonb),
    ('Oats + berries + flaxseed', 1, '[["Oats",60],["Mixed berries",100],["Ground flaxseed",10],["Milk",250],["Protein powder",30]]'::jsonb),
    ('Oats + cocoa + banana', 1, '[["Oats",60],["Cocoa powder",10],["Bananas",120],["Milk",250],["Protein powder",30]]'::jsonb),
    ('Oats + walnuts', 1, '[["Oats",60],["Walnuts",20],["Milk",250],["Protein powder",30]]'::jsonb),
    ('Scrambled eggs on toast', 1, '[["Eggs",110],["Bread",80],["Butter",10]]'::jsonb),
    ('Nuts + fruit + yogurt', 1, '[["Peanuts / mixed nuts",30],["Fruit for snacks",150],["Greek yogurt",150]]'::jsonb),
    ('Boiled eggs + fruit', 1, '[["Eggs",110],["Fruit for snacks",150]]'::jsonb),
    ('Rice cakes + nut butter', 1, '[["Rice cakes",25],["Nut butter",20]]'::jsonb),
    ('Greek yogurt only', 1, '[["Greek yogurt",200]]'::jsonb)
),
inserted_recipes as (
  insert into recipes (title, meal_slot, servings, calorie_estimate, source, visibility)
  select
    rd.title, 'breakfast', rd.servings,
    (select round(sum((elem->>1)::numeric * i.calories_per_unit))
       from jsonb_array_elements(rd.ingredients_json) elem
       join ingredients i on i.name = elem->>0 and i.source = 'system-seeded'),
    'system-seeded', 'community'
  from recipe_defs rd
  returning id, title
)
insert into recipe_ingredients (recipe_id, ingredient_id, quantity, display_order)
select
  ir.id, i.id, (elem->>1)::numeric, ord.ordinality
from recipe_defs rd
join inserted_recipes ir on ir.title = rd.title
cross join lateral jsonb_array_elements(rd.ingredients_json) with ordinality as ord(elem, ordinality)
join ingredients i on i.name = ord.elem->>0 and i.source = 'system-seeded';
