CREATE TABLE IF NOT EXISTS ingredient (
    id          INTEGER PRIMARY KEY AUTOINCREMENT,
    name        TEXT NOT NULL UNIQUE,   
);

CREATE TABLE IF NOT EXISTS recipe(
    id                  INTEGER PRIMARY KEY AUTOINCREMENT,
    title               TEXT NOT NULL,
    source_url          TEXT,
    image_url           TEXT,
    description         TEXT,
    preparation_time    TEXT,
    kcal_100g           TEXT,
    preparation         TEXT

);

CREATE TABLE IF NOT EXISTS przepis_skladnik (
    id                        INTEGER PRIMARY KEY AUTOINCREMENT,
    recipe_id                 INTEGER NOT NULL REFERENCES recipe(id) ON DELETE CASCADE,
    ingredient_main_id        INTEGER NOT NULL REFERENCES ingredient(id),
    ingredient_alt1_id        INTEGER          REFERENCES ingredient(id),  -- nullable
    ingredient_alt2_id        INTEGER          REFERENCES ingredient(id),  -- nullable
    ingredient_alt3_id        INTEGER          REFERENCES ingredient(id),  -- nullable
    ingredient_alt4_id        INTEGER          REFERENCES ingredient(id),  -- nullable
    original_text             TEXT             
    quantity                  TEXT
);

