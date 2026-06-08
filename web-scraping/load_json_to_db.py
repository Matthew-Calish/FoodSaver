import sqlite3
import json
from normalizer import IngredientNormalizer
from pathlib import Path

name_to_new_id = {}

# Loads normalized ingredients to database
def load_json_ingredients_to_db(json_dir_path, db_name):
    directory = Path(json_dir_path)
    with sqlite3.connect(db_name) as conn:
        cursor = conn.cursor()
        cursor.execute("PRAGMA foreign_keys = ON;")

        for file_path in directory.glob('*.json'):
            print(f"Processing {file_path}")
            try:
                with open(file_path, 'r', encoding='utf-8') as file:
                    ingredients_data = json.load(file)

                for ingredient_data in ingredients_data:
                    recipe_id = ingredient_data["recipe_id"]

                    # print(f"id {recipe_id}, name {ingredient_data['name']}")
                    if ingredient_data['name'] not in name_to_new_id:
                        print(f"NO recipe with name: {ingredient_data['name']}!")
                        continue
                    recipe_id = name_to_new_id[ingredient_data['name']]

                    ing_name = ingredient_data["original_text"]
                    quantity_text = ingredient_data["quantity"]

                    for main_and_alt_ingredient in ingredient_data["normalized_text"]:
                        number_of_ingredients = len(main_and_alt_ingredient)
                        
                        if number_of_ingredients == 0:
                            print(f"Error: ingredient: {ing_name} has no normalized ingredients!")
                            continue

                        for ingredient in main_and_alt_ingredient:
                            cursor.execute("INSERT OR IGNORE INTO ingredient (name) VALUES (?)", (ingredient,))

                        ids = []
                        for ingredient in main_and_alt_ingredient:
                            cursor.execute("SELECT id FROM ingredient WHERE name = ?", (ingredient,))
                            result = cursor.fetchone()
                            if result:
                                ids.append(result[0])

                        main_id = ids[0]
                        alt_ids = ids[1:5] 

                        columns = ["recipe_id", "ingredient_main_id", "original_text", "quantity"]
                        values = [recipe_id, main_id, ing_name, quantity_text]
                        placeholders = ["?", "?", "?", "?"]

                        for i, alt_id in enumerate(alt_ids, start=1):
                            columns.append(f"ingredient_alt{i}_id")
                            values.append(alt_id)
                            placeholders.append("?")

                        columns_str = ", ".join(columns)
                        placeholders_str = ", ".join(placeholders)

                        cursor.execute(f"""
                            INSERT INTO recipe_ingredient ({columns_str})
                            VALUES ({placeholders_str})
                        """, tuple(values))

                conn.commit()

            except json.JSONDecodeError as e:
                print(f"Błąd formatu JSON: {e}")
            except KeyError as e:
                print(f"Brakujący klucz w danych JSON: {e}")
            except sqlite3.Error as e:
                conn.rollback()
                print(f"Wystąpił błąd bazy danych: {e}")


# Loads recipes to database and creates json (ingredient_recipieID_qty.json) with ingredients for future normalization
def load_json_recipes_to_db(json_data, db_name="recipes2.db"):
    conn = sqlite3.connect(db_name)
    cursor = conn.cursor()
    cursor.execute("PRAGMA foreign_keys = ON;")

    try:
        recipes = json.load(json_data)
        print(f"Znaleziono {len(recipes)} przepis(y) do dodania.")


        ingredients_json = []

        for recipe in recipes:
            prep_blocks = []
            if recipe["preparation"]["intro"]["text"]:
                prep_blocks.append(recipe["preparation"]["intro"]["text"])
            
            for step in recipe["preparation"]["steps"]:
                step_text = f"{step['text']}"
                prep_blocks.append(step_text)
                
            if recipe["preparation"]["outro"]["text"]:
                prep_blocks.append(recipe["preparation"]["outro"]["text"])
                
            full_preparation_text = "\n\n".join(prep_blocks)

            cursor.execute("""
                INSERT INTO recipe (title, source_url, image_url, description, preparation_time, kcal_100g, preparation)
                VALUES (?, ?, ?, ?, ?, ?, ?)
            """, (
                recipe["name"],
                recipe["source_url"],
                recipe["image_url"],
                recipe["description"],
                recipe["prep_time"],
                recipe["kcal_100g"],
                full_preparation_text
            ))
            
            recipe_id = cursor.lastrowid
            print(f"Dodano przepis: {recipe['name']} (ID: {recipe_id})")
            name_to_new_id[recipe['name']] = recipe_id

            for item in recipe["ingredients"]:
                ing_name = item["ingredient"].lower().strip()
                quantity_text = item["quantity"]

                ingredient_item = {
                    "recipe_id": recipe_id,
                    "original_text": ing_name,
                    "quantity": quantity_text,
                }

                ingredients_json.append(ingredient_item)
        
        
        path_output = "ingredient_recipeID_qty2.json"
        with open(path_output, 'w', encoding='utf-8') as f:
            json.dump(ingredients_json, f, ensure_ascii=False, indent=4)
                

        conn.commit()
        print("Wszystkie dane zostały pomyślnie zaimportowane!")

    except sqlite3.Error as e:
        conn.rollback()
        print(f"Wystąpił błąd bazy danych: {e}")
    except json.JSONDecodeError as e:
        print(f"Błąd formatu JSON: {e}")
    except KeyError as e:
        print(f"Brakujący klucz w danych JSON: {e}")
    finally:
        if conn:
            conn.close()

# old method of loading recipes and normalization of ingredients
def load_json_to_db(json_data, db_name="recipes2.db"):
    conn = sqlite3.connect(db_name)
    cursor = conn.cursor()
    cursor.execute("PRAGMA foreign_keys = ON;")

    try:
        recipes = json.load(json_data)
        print(f"Znaleziono {len(recipes)} przepis(y) do dodania.")
        normalizer = IngredientNormalizer()

        for recipe in recipes:
            prep_blocks = []
            if recipe["preparation"]["intro"]["text"]:
                prep_blocks.append(recipe["preparation"]["intro"]["text"])
            
            for step in recipe["preparation"]["steps"]:
                step_text = f"Krok {step['step']} - {step['name']}:\n{step['text']}"
                prep_blocks.append(step_text)
                
            if recipe["preparation"]["outro"]["text"]:
                prep_blocks.append(recipe["preparation"]["outro"]["text"])
                
            full_preparation_text = "\n\n".join(prep_blocks)

            cursor.execute("""
                INSERT INTO recipe (title, source_url, image_url, description, preparation_time, kcal_100g, preparation)
                VALUES (?, ?, ?, ?, ?, ?, ?)
            """, (
                recipe["name"],
                recipe["source_url"],
                recipe["image_url"],
                recipe["description"],
                recipe["prep_time"],
                recipe["kcal_100g"],
                full_preparation_text
            ))
            
            recipe_id = cursor.lastrowid
            print(f"Dodano przepis: {recipe['name']} (ID: {recipe_id})")

            for item in recipe["ingredients"]:
                ing_name = item["ingredient"].lower().strip()
                quantity_text = item["quantity"]

                ingredient_list = normalizer.normalize(ing_name)
                
                for main_and_alt_ingredient in ingredient_list:
                    number_of_ingredients = len(main_and_alt_ingredient)
                    
                    if number_of_ingredients == 0:
                        continue

                    for ingredient in main_and_alt_ingredient:
                        cursor.execute("INSERT OR IGNORE INTO ingredient (name) VALUES (?)", (ingredient,))

                    ids = []
                    for ingredient in main_and_alt_ingredient:
                        cursor.execute("SELECT id FROM ingredient WHERE name = ?", (ingredient,))
                        result = cursor.fetchone()
                        if result:
                            ids.append(result[0])

                    main_id = ids[0]
                    alt_ids = ids[1:5] 

                    columns = ["recipe_id", "ingredient_main_id", "original_text", "quantity"]
                    values = [recipe_id, main_id, ing_name, quantity_text]
                    placeholders = ["?", "?", "?", "?"]

                    for i, alt_id in enumerate(alt_ids, start=1):
                        columns.append(f"ingredient_alt{i}_id")
                        values.append(alt_id)
                        placeholders.append("?")

                    columns_str = ", ".join(columns)
                    placeholders_str = ", ".join(placeholders)

                    cursor.execute(f"""
                        INSERT INTO recipe_ingredient ({columns_str})
                        VALUES ({placeholders_str})
                    """, tuple(values))

        conn.commit()
        print("Wszystkie dane zostały pomyślnie zaimportowane!")

    except sqlite3.Error as e:
        conn.rollback()
        print(f"Wystąpił błąd bazy danych: {e}")
    except json.JSONDecodeError as e:
        print(f"Błąd formatu JSON: {e}")
    except KeyError as e:
        print(f"Brakujący klucz w danych JSON: {e}")
    finally:
        if conn:
            conn.close()
    
if __name__ == "__main__":
    database_name = "recipes2.db"
    with open("recipes2.json", "r", encoding="utf-8") as f:
        load_json_recipes_to_db(f, db_name=database_name)
    load_json_ingredients_to_db("normalization_results2", database_name)
