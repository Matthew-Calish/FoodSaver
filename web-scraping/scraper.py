import requests
from bs4 import BeautifulSoup, NavigableString
import json
import os
import time
import random
import re

def load_data(file_path):
    if os.path.exists(file_path):
        with open(file_path, 'r', encoding='utf-8') as f:
            try:
                return json.load(f)
            except json.JSONDecodeError:
                return []
    return []

def save_data(file_path, data):
    with open(file_path, 'w', encoding='utf-8') as f:
        json.dump(data, f, ensure_ascii=False, indent=4)

def clean_text(text):
    text = text.replace('\xa0', ' ')
    return re.sub(r'\s+', ' ', text).strip()

def make_request_with_retries(url, headers, max_retries=3):
    error_delay = 2.0 
    
    for attempt in range(1, max_retries + 1):
        try:
            response = requests.get(url, headers=headers, timeout=10)
            
            if response.status_code == 200:
                return response
            else:
                print(f"  [Attempt {attempt}/{max_retries}] Error downloading {url}: Code {response.status_code}")
                
        except requests.exceptions.RequestException as e:
            print(f"  [Attempt {attempt}/{max_retries}] Exception while downloading {url}: {e}")
        
        if attempt < max_retries:
            print(f"  Waiting {error_delay} seconds before retrying...")
            time.sleep(error_delay)
            error_delay *= 2

    print(f"  Failed to download {url} after {max_retries} attempts.")
    return None

def get_recipe_urls(page_url):
    print(f"Searching for recipes on page: {page_url} ...")
    headers = {
        "User-Agent": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/114.0.0.0 Safari/537.36"
    }
    
    response = make_request_with_retries(page_url, headers)
    
    if not response:
        return []

    soup = BeautifulSoup(response.text, 'html.parser')
    urls = set()
    
    main_container = soup.find('div', class_='res-col-con')

    if main_container:
        articles = main_container.find_all('article', class_='res-col')
        for article in articles:
            title_section = article.find('div', class_='col-title')
            if title_section:
                link_tag = title_section.find('a')
                if link_tag:
                    href = link_tag.get('href')
                    full_url = f"https://aniagotuje.pl{href}"
                    urls.add(full_url)
            
    url_list = list(urls)
    print(f"Found {len(url_list)} unique links on this subpage.")
    return url_list

def get_urls_from_multiple_pages(num_pages_from, num_pages_to):
    all_found_urls = set()
    
    num_pages = num_pages_to - num_pages_from + 1
    for i in range(num_pages_from, num_pages_to + 1):
        if i == 1:
            page_url = "https://aniagotuje.pl/" 
        else:
            page_url = f"https://aniagotuje.pl/strona/{i}"
            
        print(f"\n--- Scanning subpage {i} of {num_pages_to} ---")
        urls_from_subpage = get_recipe_urls(page_url)
        all_found_urls.update(urls_from_subpage)
        
        if i < num_pages_to:
            delay = random.uniform(1.5, 3.0)
            print(f"Waiting {delay:.2f} s before checking the next page...")
            time.sleep(delay)
            
    url_list = list(all_found_urls)
    print(f"\nTotal collected {len(url_list)} unique recipes to download from all pages.")
    return url_list

def download_recipes(url_list, recipes_file="recipes.json", ingredients_file="ingredients.json", html_dir="html_recipes"):
    if not url_list:
        print("No URLs to download.")
        return

    os.makedirs(html_dir, exist_ok=True)

    headers = {
        "User-Agent": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/114.0.0.0 Safari/537.36"
    }

    all_recipes = load_data(recipes_file)
    global_ingredients = set(load_data(ingredients_file))

    saved_urls = {p.get("source_url") for p in all_recipes if "source_url" in p}

    print("\n--- Starting to download recipe details ---")
    for i, url in enumerate(url_list):
        if url in saved_urls:
            print(f"Skipped (already in {recipes_file}): {url}")
            continue

        delay = random.uniform(1.5, 3.5)
        print(f"{i+1}/{len(url_list)} Waiting {delay:.2f} s... Downloading: {url}")
        time.sleep(delay)

        response = make_request_with_retries(url, headers)
        
        if not response:
            continue

        html_filename = url.strip('/').split('/')[-1] + ".html"
        html_filepath = os.path.join(html_dir, html_filename)
        
        with open(html_filepath, 'w', encoding='utf-8') as html_file:
            html_file.write(response.text)
        print(f"  Saved raw HTML to: {html_filepath}")

        soup = BeautifulSoup(response.text, 'html.parser')

        name_elem = soup.find('h1', itemprop='name')
        name = clean_text(name_elem.text) if name_elem else "No name"

        image_elem = soup.find('meta', itemprop='image')
        image_url = image_elem['content'] if image_elem else None

        description_elem = soup.find('meta', itemprop='description')
        description = clean_text(description_elem['content']) if description_elem else "No description"

        prep_time = "No data"
        recipe_info = soup.find('p', class_='recipe-info')
        if recipe_info:
            for strong in recipe_info.find_all('strong'):
                if "Czas przygotowania:" in strong.text:
                    prep_time = clean_text(strong.next_sibling)
                    break

        kcal = "No data"
        kcal_elem = soup.find('span', itemprop='calories')
        if kcal_elem:
            kcal = clean_text(kcal_elem.text)

        full_ingredients = []
        ingredient_list = soup.select('ul.recipe-ing-list li')
        
        for li in ingredient_list:
            ingredient_name = li.find('span', class_='ingredient')
            ingredient_qty = li.find('span', class_='qty')
            
            if ingredient_name:
                clean_name = clean_text(ingredient_name.text)
                full_ingredients.append({
                    "ingredient": clean_name,
                    "quantity": clean_text(ingredient_qty.text) if ingredient_qty else "as desired/none"
                })
                global_ingredients.add(clean_name.lower())

        preparation = {
            "intro": {"text": "", "image_url": None},
            "steps": [],
            "outro": {"text": "", "image_url": None}
        }
        
        steps_div = soup.find('div', class_='steps')
        
        if steps_div:
            intro_texts = []
            intro_img = None
            for prev_node in steps_div.previous_siblings:
                if prev_node.name == 'h2':
                    break
                if isinstance(prev_node, NavigableString):
                    text = clean_text(str(prev_node))
                    if text:
                        intro_texts.insert(0, text)
                elif prev_node.name == 'p':
                    intro_texts.insert(0, clean_text(prev_node.text))
                elif prev_node.name == 'div' and 'img-placeholder' in prev_node.get('class', []):
                    img_tag = prev_node.find('img')
                    if img_tag and not intro_img:
                        intro_img = img_tag.get('src')
            
            preparation["intro"]["text"] = " ".join(intro_texts).strip()
            preparation["intro"]["image_url"] = intro_img
            
            step_divs = steps_div.find_all('div', class_='step', itemprop='recipeInstructions')
            for idx, step_element in enumerate(step_divs, 1):
                name_span = step_element.find('span', itemprop='name')
                step_name = clean_text(name_span.text) if name_span else f"Krok {idx}"
                
                text_div = step_element.find('div', itemprop='text')
                step_text = ""
                if text_div:
                    step_text = clean_text(" ".join([p.text for p in text_div.find_all('p')]))
                
                img_tag = step_element.find('img')
                step_img = img_tag.get('src') if img_tag else None
                
                preparation["steps"].append({
                    "step": idx,
                    "name": step_name,
                    "text": step_text,
                    "image_url": step_img
                })
                
            outro_texts = []
            outro_img = None
            for next_node in steps_div.next_siblings:
                if isinstance(next_node, NavigableString):
                    text = clean_text(str(next_node))
                    if text:
                        outro_texts.append(text)
                elif next_node.name == 'p':
                    outro_texts.append(clean_text(next_node.text))
                elif next_node.name == 'div' and 'img-placeholder' in next_node.get('class', []):
                    img_tag = next_node.find('img')
                    if img_tag and not outro_img:
                        outro_img = img_tag.get('src')
                        
            preparation["outro"]["text"] = " ".join(outro_texts).strip()
            preparation["outro"]["image_url"] = outro_img

        recipe_data = {
            "name": name,
            "source_url": url,
            "image_url": image_url,
            "description": description,
            "prep_time": prep_time,
            "kcal_100g": kcal,
            "ingredients": full_ingredients,
            "preparation": preparation
        }

        all_recipes.append(recipe_data)

    save_data(recipes_file, all_recipes)
    save_data(ingredients_file, sorted(list(global_ingredients)))
    
    print(f"\nDone! Files '{recipes_file}' and '{ingredients_file}' have been updated.")

if __name__ == "__main__":
    print("=== AUTOMATIC RECIPE SCRAPER ===")


    start = time.time()
    
    urls_to_download = get_urls_from_multiple_pages(1, 50)
    
    if urls_to_download:
        download_recipes(urls_to_download)
    else:
        print("No recipes found to download.")

    end = time.time()
    print(end - start) 