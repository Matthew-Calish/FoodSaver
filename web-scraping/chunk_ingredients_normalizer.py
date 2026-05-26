import json
from normalizer_ai import process_ingredients_list
import argparse
import time
import os


# ingredients len = 5250
def normalize_ingredients_from_json(chunk_id=0, chunk_size=None, chunk_from=None, chunk_to=None):
    if chunk_size is None:
        print("Error chunk_size must be specified")
        return

    if (chunk_from is None and chunk_to is not None) or (chunk_from is not None and chunk_to is None):
        print("Error: 'chunk_from' and 'chunk_to' should be both specified!")
        return

    if chunk_from is None and chunk_to is None:
        chunk_from = chunk_id
        chunk_to = chunk_id

    if chunk_from > chunk_to:
        print("Error chunk_from must be <= than chunk_to")
        return

    path_orig = "ingredient_recipeID_qty.json"
        
    with open(path_orig, 'r', encoding='utf-8') as file:
        data_orig = json.load(file)

    print(f"Loaded {len(data_orig)} data")

    chunks = [data_orig[i:i+chunk_size] for i in range(0, len(data_orig), chunk_size)]
    total_chunks = len(chunks)
    print(f"{total_chunks} chunks, {chunk_size} per size")

    pad = len(str(total_chunks))

    if chunk_from < 0 or chunk_to >= total_chunks:
        print(f"Error: Range {chunk_from}-{chunk_to} out of bounds. Max index is {total_chunks - 1}.")
        return

    request_per_min = 15
    wait_time = 60 / request_per_min

    os.makedirs("gemini_output", exist_ok=True)
    os.makedirs("results", exist_ok=True)
    
    for chunk_id in range(chunk_from, chunk_to + 1):
        print(f"Processing {chunk_id}/{chunk_to}")

        chunk = chunks[chunk_id]
        ingredients = [item['original_text'] for item in chunk]

        process_output_path = f"gemini_output/{chunk_id:0{pad}d}_{total_chunks}.json"

        start = time.time()
        simple_ingredients = process_ingredients_list(ingredients, output_file=process_output_path)

        if len(simple_ingredients) != len(chunk):
            print(f"Error: Expected {len(chunk)} items, but got {len(simple_ingredients)} items in the processed data.")
            return
        
        for index in range(len(simple_ingredients)):
            chunk[index]['normalized_text'] = simple_ingredients[index]

        path_output = f"normalization_results/ingredients_normalized_{chunk_id:0{pad}d}_{total_chunks}.json"
        with open(path_output, 'w', encoding='utf-8') as f:
            json.dump(chunk, f, ensure_ascii=False, indent=4)
        
        elapsed = time.time() - start
        print(f"Elapsed: {elapsed}")

        if (chunk_id<chunk_to and elapsed < wait_time):
            print(f"Waiting {wait_time - elapsed}s")
            time.sleep(wait_time - elapsed)

if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--chunk_id", type=int)
    parser.add_argument("--chunk_size", type=int)
    parser.add_argument("--chunk_from", type=int)
    parser.add_argument("--chunk_to", type=int)
    args = parser.parse_args()

    kwargs = {k: v for k, v in vars(args).items() if v is not None}

    normalize_ingredients_from_json(**kwargs)

 

 