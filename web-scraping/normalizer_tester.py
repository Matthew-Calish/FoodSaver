import re
import json
import spacy
import random
import sys
import argparse
from pathlib import Path
from normalizer import IngredientNormalizer

def run_tester(path, preview=False):
    try:
        with open('ingredients.json', 'r', encoding='utf-8') as f:
            data = json.load(f)
    except FileNotFoundError:
        print("[!] File ingredients.json not found in this folder!")
        return

    print("Test data loaded. Running normalization...")
    normalizer = IngredientNormalizer()
    normalizer.preview = preview
    
    test_sample = data 

    results = [] 
    
    for line in test_sample:
        normalized = normalizer.normalize(line, preview)
        
        result = {
            "original" : line,
            "normalized" : normalized
        }
        if preview:
            print(result)
        results.append(result)

    print(f"Normalization completed. Processed {len(results)} entries. Saving results to {path}")    
    with open(path, 'w', encoding='utf-8') as f:
        json.dump(results, f, ensure_ascii=False, indent=4)
    
def my_testing():
    normalizer = IngredientNormalizer()
    
    tests = [
        "liść laurowy i ziele angielskie",
        "liście laurowe",
        "sól i pieprz",
        "duży pęczek botwinki z buraczkami",
        "fasolka szparagowa żółta lub zielona", 
        "młoda kapusta np. stożkowa",
        "świeżo wyciśnięty sok z cytryny",
        "świeże pieczywo, np. bagietka",
        "1-2 małe ząbki czosnku - można pominąć",
        "1-2 łyżka świeżo wyciśniętego soku z cytryny - lub mniej",
        "1-2 łyżki śmietanki kremówki 30 % lub śmietanki 18 % do sosów",
        "1-2 łyżki świeżo wyciśniętego soku z cytryny", 
        "1,5 kg świeżych ogórków gruntowych",
        "świeży ogórek gruntowy",
        "1 łyżka tartego imbiru - około 15 g",
        "tarty imbir",
    ]
    
    for t in tests:
        print(f"ORIGINAL: {t}")
        normalized = normalizer.normalize(t)
        print(f"RESULT:    {normalized}\n")

if __name__ == '__main__':
    # my_testing()
    # run_tester()
    parser = argparse.ArgumentParser(description="Normalizacja składników PL")
    parser.add_argument("-n", "--normalize", 
                        help="Normalizuje argument")
    parser.add_argument("-t", "--test", action="store_true", 
                        help="Uruchomic funkcję my_testing() zamiast pełnej normalizacji z pliku")
    parser.add_argument("--input", default="ingredients.json",
                        help="Plik JSON z listą składników")
    parser.add_argument("--output", default="tester_results.json",
                        help="Plik wyjściowy (tester_results.json)")
    parser.add_argument("-p", "--preview", action="store_true",
                        help="Wyświetl wyniki w konsoli")
    
    args = parser.parse_args()

    #print(args)
 
    src = Path(args.input)
    if not src.exists():
        print(f"[ERR] Nie znaleziono pliku: {src}", file=sys.stderr)
        sys.exit(1)

    if args.normalize:
        normalizer = IngredientNormalizer()
        normalizer.preview = args.preview
        result = normalizer.normalize(args.normalize, preview=args.preview)
        print(f"Normalized: {result}") 
    elif args.test:
        my_testing()
    else:
        run_tester(args.output, preview=args.preview)
 