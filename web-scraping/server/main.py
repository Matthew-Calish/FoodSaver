import sqlite3
from fastapi import FastAPI, HTTPException
from pydantic import BaseModel
from typing import List

from pathlib import Path
import sys

parent_dir = str(Path(__file__).resolve().parent.parent)
sys.path.append(parent_dir)

from normalizer import IngredientNormalizer

app = FastAPI(title="Recipe API")

class IngredientRequest(BaseModel):
    ingredients: List[str]

def get_db_connection():
    conn = sqlite3.connect('recipes.db')
    conn.row_factory = sqlite3.Row 
    return conn

def names_to_ids(ingredient_names):
    print(f"Request: {ingredient_names}")
    if not ingredient_names:
        return []

    # normalizer = IngredientNormalizer()
    normalized_names = set()
    for name in ingredient_names:
        # normalized = normalizer.normalize(name.strip().lower())

        # for group in normalized:
        #     for n in group:
        #         normalized_names.add(n)

        # if len(normalized) > 0:
        #     print(f"Normalized: '{name}' -> {normalized}")
        # else:
        #     print(f"Normalization failed: '{name}'")
        normalized_names.add(name)



    if not normalized_names:
        return []

    ingredient_names = list(normalized_names)
        
    conn = get_db_connection()
    try:
        cursor = conn.cursor()
        name_placeholders = ', '.join(['?'] * len(ingredient_names))
        cursor.execute(f"SELECT id, name FROM ingredient WHERE name IN ({name_placeholders})", tuple(ingredient_names))
        db_ingredients = cursor.fetchall()

        if not db_ingredients:
            return []

        id_to_name = {row["id"]: row["name"] for row in db_ingredients}
        for name in ingredient_names:
            if name not in id_to_name.values():
                print(f"Ingredient '{name}' not found in database.!")
        
        ingredient_ids = list(id_to_name.keys())
        return ingredient_ids
    finally:
        conn.close()

def search_recipes_by_ids(ingredient_ids):
    if not ingredient_ids:
        return {"message": "Please provide valid ingredients found in the database.", "recipes": []}
    conn = get_db_connection()
    
    try:
        cursor = conn.cursor()
        placeholders = ', '.join(['?'] * len(ingredient_ids))
        params = tuple(ingredient_ids) * 5

        query = f"""
            SELECT 
                r.id, 
                r.title,
                r.source_url,
                r.image_url,
                r.description,
                r.preparation,
                r.preparation_time,
                r.kcal_100g,
                COUNT(ri.id) as total_ingredients,
                SUM(
                    CASE WHEN ri.ingredient_main_id IN ({placeholders}) 
                           OR ri.ingredient_alt1_id IN ({placeholders})
                           OR ri.ingredient_alt2_id IN ({placeholders})
                           OR ri.ingredient_alt3_id IN ({placeholders})
                           OR ri.ingredient_alt4_id IN ({placeholders})
                    THEN 1 ELSE 0 END
                ) as matched_ingredients 
            FROM recipe r
            JOIN recipe_ingredient ri ON r.id = ri.recipe_id
            GROUP BY r.id
            HAVING matched_ingredients > 0
            ORDER BY 
                matched_ingredients DESC, 
                total_ingredients ASC
            LIMIT 20
        """

        cursor.execute(query, params)
        rows = cursor.fetchall()

        if not rows:
            return {"found": 0, "recipes": []}

        recipe_ids = [row["id"] for row in rows]
        recipe_placeholders = ', '.join(['?'] * len(recipe_ids))

        ingredients_query = f"""
            SELECT recipe_id, ingredient_main_id, ingredient_alt1_id, ingredient_alt2_id, ingredient_alt3_id, ingredient_alt4_id, original_text
            FROM recipe_ingredient
            WHERE recipe_id IN ({recipe_placeholders})
        """
        cursor.execute(ingredients_query, tuple(recipe_ids))
        ingredient_rows = cursor.fetchall()
        
        all_ingredient_ids = {
            val 
            for ing_row in ingredient_rows 
            for col in ["ingredient_main_id", "ingredient_alt1_id", "ingredient_alt2_id", "ingredient_alt3_id", "ingredient_alt4_id"]
            if (val := ing_row[col]) is not None
        }
        
        ingredients_placeholders = ', '.join(['?'] * len(all_ingredient_ids))

        ingredient_name_query = f"""
            SELECT id, name FROM ingredient
            WHERE id IN ({ingredients_placeholders})
        """
        cursor.execute(ingredient_name_query, tuple(all_ingredient_ids))
        ingredient_id_to_name = {row["id"]: row["name"] for row in cursor.fetchall()}

        user_ingredients_set = set(ingredient_ids)
        
        flat_matched_ingredients = {}
        grouped_matched_ingredients = {}
        ingredients_by_recipe = {}

        for ing_row in ingredient_rows:
            r_id = ing_row["recipe_id"]
            ingredient_text = ing_row["original_text"]
            
            flat_matched_ingredients.setdefault(r_id, [])
            ingredients_by_recipe.setdefault(r_id, []).append(ingredient_text)
            grouped_matched_ingredients.setdefault(r_id, {})

            columns = ["ingredient_main_id", "ingredient_alt1_id", "ingredient_alt2_id", "ingredient_alt3_id", "ingredient_alt4_id"]
            
            for col in columns:
                val = ing_row[col]
                if val in user_ingredients_set:
                    ing_name = ingredient_id_to_name.get(val, f"Unknown Ingredient {val}")
                    flat_matched_ingredients[r_id].append(ing_name)
                    grouped_matched_ingredients[r_id].setdefault(ingredient_text, set()).add(ing_name)

        recipes_result = []
        for row in rows:
            r_id = row["id"]
            
            matched_grouped_dict = {
                ing_text: list(ing_set) 
                for ing_text, ing_set in grouped_matched_ingredients.get(r_id, {}).items()
            }

            recipes_result.append({
                "recipe_id": r_id,
                "title": row["title"],

                "matched_count": row["matched_ingredients"],
                "total_count": row["total_ingredients"],
                "missing_count": row["total_ingredients"] - row["matched_ingredients"],

                "ingredients": ingredients_by_recipe.get(r_id, []),
                "matched_ingredients_flat": flat_matched_ingredients.get(r_id, []),
                "matched_ingredients_grouped": matched_grouped_dict,

                "source_url": row["source_url"],
                "image_url": row["image_url"],
                "description": row["description"],
                "prep_time": row["preparation_time"],
                "kcal_100g": row["kcal_100g"],
                "preparation": row["preparation"]
            })

        return {"found": len(recipes_result), "recipes": recipes_result}

    finally:
        conn.close()

@app.post("/api/recipes/search")
def search_recipes(request: IngredientRequest):
    """
    Search for recipes by providing a list of ingredient names.
    """
    try:
        ingredient_ids = names_to_ids(request.ingredients)
        result = search_recipes_by_ids(ingredient_ids)
        return result
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))