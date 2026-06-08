import sqlite3

def create_database(db_name="recipes2.db"):
    conn = sqlite3.connect(db_name)
    cursor = conn.cursor()

    cursor.execute("PRAGMA foreign_keys = ON;")

    sql_script = """
    CREATE TABLE IF NOT EXISTS ingredient (
        id          INTEGER PRIMARY KEY AUTOINCREMENT,
        name        TEXT NOT NULL UNIQUE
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

    CREATE TABLE IF NOT EXISTS recipe_ingredient (
        id                  INTEGER PRIMARY KEY AUTOINCREMENT,
        recipe_id           INTEGER NOT NULL REFERENCES recipe(id) ON DELETE CASCADE,
        ingredient_main_id  INTEGER NOT NULL REFERENCES ingredient(id),
        ingredient_alt1_id  INTEGER          REFERENCES ingredient(id),  -- nullable
        ingredient_alt2_id  INTEGER          REFERENCES ingredient(id),  -- nullable
        ingredient_alt3_id  INTEGER          REFERENCES ingredient(id),  -- nullable
        ingredient_alt4_id  INTEGER          REFERENCES ingredient(id),  -- nullable
        original_text       TEXT ,            
        quantity            INTEGER
    );
    """

    try:
        cursor.executescript(sql_script)
        conn.commit()
        print(f"Baza danych '{db_name}' oraz tabele zostały utworzone pomyślnie!")
    except sqlite3.Error as e:
        print(f"Wystąpił błąd bazy danych: {e}")
    finally:
        if conn:
            conn.close()

if __name__ == "__main__":
    create_database()