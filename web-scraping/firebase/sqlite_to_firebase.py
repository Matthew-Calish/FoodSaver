import sqlite3
import re
import firebase_admin
from firebase_admin import credentials
from firebase_admin import firestore

cred = credentials.Certificate('creds_foodsaver.json')
firebase_admin.initialize_app(cred)
db = firestore.client()
print("Connected to Firebase!")

conn = sqlite3.connect('recipes2.db')
cursor = conn.cursor()

cursor.execute("SELECT id, name FROM ingredient")
ingredients_map = {row[0]: row[1] for row in cursor.fetchall()}
print(f"Loaded {len(ingredients_map)} ingredients into memory.")

cursor.execute("""
    SELECT id, title, source_url, image_url, description, 
           preparation_time, kcal_100g, preparation 
    FROM recipe
""")
recipes = cursor.fetchall()

print(f"Found {len(recipes)} recipes. Starting migration...")

def safe_cast(val, cast_type):
    return cast_type(val) if val is not None else None

for r in recipes:
    recipe_id = r[0]

    raw_preparation = r[7].split("\n\n")
    preparation = []

    for step in raw_preparation:
        # re.sub(pattern, replacement, string)
        # ^Krok   -> Looks for "Krok " at the start (^) of the string
        # \d+     -> Looks for one or more digits (so it works for 4, 12, 100, etc.)
        # \s*-\s* -> Looks for the hyphen, allowing for spaces before or after it
    
        clean_text = re.sub(r"^Krok \d+\s*-\s*", "", step)
        preparation.append(clean_text)
    

    recipe_document = {
        "title": safe_cast(r[1], str),
        "url": safe_cast(r[2], str),
        "imageUrl": safe_cast(r[3], str),
        "desc": safe_cast(r[4], str),
        "prepTime": safe_cast(r[5], str),
        "kcal_100g": safe_cast(r[6], int),
        "preparation": raw_preparation,
        "search_ingredients": [], # The flat array for Firebase querying
        "ingredients": []  # The structured array for your Flutter UI
    }

    cursor.execute("""
        SELECT ingredient_main_id, ingredient_alt1_id, ingredient_alt2_id, 
               ingredient_alt3_id, ingredient_alt4_id, original_text, quantity 
        FROM recipe_ingredient 
        WHERE recipe_id = ?
    """, (recipe_id,))
    
    linked_ingredients = cursor.fetchall()
    
    search_ingredients_set = set()

    for row in linked_ingredients:
        main_id = safe_cast(row[0], int)
        alt_ids = [safe_cast(alt_id, int) for alt_id in row[1:5] if alt_id is not None] 
        original_text = safe_cast(row[5], str)
        quantity = safe_cast(row[6], str) if row[6] != "as desired/none" else None

        main_name = safe_cast(ingredients_map.get(main_id), str)
        alt_names = [safe_cast(ingredients_map.get(alt_id), str) for alt_id in alt_ids]

        recipe_document["ingredients"].append({
            "name": main_name,
            "alternatives": alt_names,
            "original_text": original_text,
            "quantity": quantity
        })

        if main_name:
            search_ingredients_set.add(main_name)
        for alt in alt_names:
            search_ingredients_set.add(alt)

    recipe_document["search_ingredients"] = list(search_ingredients_set)

    db.collection('recipes2').add(recipe_document)
    print(f"Migrated: {recipe_document['title']}")

print("Migration successfully completed! Check your Firebase Console.")