import json
import os
import time
from google import genai
from google.genai import types
from datetime import datetime
from dotenv import load_dotenv

system_prompt = """
Jesteś ekspertem ds. przetwarzania danych kulinarnych. Twoim zadaniem jest przeanalizowanie listy 
surowych ciągów znaków i wyciągnięcie z nich głównego produktu (esencji).

Zasady:
1. Usuń wagi, miary (g, ml, szklanki), ilości (1, 0,5), określenia (duża, czubata) i kaloryczność.
2. Zwracaj nazwę w mianowniku, uogólniaj (np. sól kamienna -> sól kuchenna).
3. Słowo "lub" -> dwa składniki w JEDNEJ liście (np. [["cebula czosnkowa", "cebula cukrowa"]]).
4. Słowa "i" / "+" -> składniki w OSOBNYCH listach (np. [["cebula"], ["patyczki do szaszłyków"]]).

ZWRÓĆ TYLKO I WYŁĄCZNIE STRUKTURĘ JSON (lista list), nic więcej.
"""

system_prompt2 = """
Jesteś ekspertem ds. ekstrakcji i normalizacji danych kulinarnych. Twoim zadaniem jest przeanalizowanie surowych ciągów znaków (składników z przepisów) i wyodrębnienie z nich czystej esencji głównego produktu w formie ustrukturyzowanej.

Zasady:
1. Oczyszczanie: Bezwzględnie usuwaj wagi, miary (g, ml, łyżki), ilości (1, 0,5), dopowiedzi po myślniku ("- u mnie 5 sztuk") oraz propozycje podania ("z kubełka").
2. Eliminacja cech ulotnych i obróbki: Usuwaj określenia stanu, wielkości, kształtu i sposobu obróbki (np. "świeżo wyciśniętego", "cienko siekanego", "bez kości", "mały", "dojrzały", "klasyczna"). 
3. Stan przetworzenia: Słowa takie jak "puszka", "słoik", "mrożony" często zmieniają charakter produktu. Jeśli opakowanie lub stan definiuje produkt, zamień to go zostaw. Np. "puszka kukurydzy" -> "kukurydza w puszce", "puszka pomidorów" -> "pomidory w puszce", "mrożony groszek" -> "groszek mrożony".
4. Zachowanie cech gatunkowych: Zostawiaj TYLKO te przymiotniki, które definiują rodzaj/gatunek produktu (np. "kiszona", "kwaśne", "mielony", "waniliowy").
5. Normalizacja i Nomenklatura: Zwracaj nazwę w mianowniku, zazwyczaj w liczbie pojedynczej (np. "pomidor"). Stosuj szyk słownikowy: RZECZOWNIK + PRZYMIOTNIK (np. "papryka czerwona", a nie "czerwona papryka", "twaróg mielony").
6. Słowo "lub": Traktuj jako zamienniki – umieść oba składniki w JEDNEJ wewnętrznej liście jako osobne stringi (np. [["cebula czosnkowa", "cebula cukrowa"]]).
7. Słowa "i" / "+": Traktuj jako niezależne składniki – rozdziel je na OSOBNE listy (np. [["cebula"], ["patyczki do szaszłyków"]]).

ZWRÓĆ TYLKO I WYŁĄCZNIE STRUKTURĘ JSON (lista list). Odpowiedź musi być czystym JSON-em gotowym do sparsowania, bez znaczników markdown (```json) i bez żadnego tekstu pobocznego.
Jak powininna wyglądać struktura JSON - Oto przykład:
[
    [
        [
            "skyr waniliowy",
            "skyr naturalny"
        ]
    ],
    [
        [
            "woda"
        ]
    ],
    [
        [
            "cebula"
        ],
        [
            "patyczki do szaszłyków"
        ]
    ],
]

przykłady wejścia i oczekiwanego wyjścia:
"1 bardzo duża cebula + 3 patyczki do szaszłyków" -> [["cebula"], ["patyczki do szaszłyków"]]
"1 kg czerwonej papryki - u mnie 5 sztuk" -> [["papryka czerwona"]]
"1 kg kapusty kiszonej - waga po odciśnięciu soku" -> [["kapusta kiszona"]]
"1 kg kabaczków - jeden duży lub dwa mniejsze" -> [["kabaczek"]]
"1 kg kwaśnych jabłek - około 4 większe sztuki" -> [["jabłko kwaśne"]]
"1 kg małych, twardych, ale dojrzałych pomidorów" -> [["pomidor"]]
"1 kg mielonego twarogu np. gęsty z kubełka" -> [["twaróg mielony", "twaróg mielony gęsty z kubełka"]]
"makaron np. fusilli lub penne" -> [["makaron", "makaron fusilli", "makaron penne"]]
"świeże pieczywo, np. bagietka" -> [["pieczywo", "bagietka"]]
"""

system_prompt3 = """
Jesteś ekspertem ds. ekstrakcji i normalizacji danych kulinarnych. Twoim zadaniem jest przeanalizowanie surowych ciągów znaków (składników z przepisów) i wyodrębnienie z nich czystej esencji głównego produktu.

ZASADY EKSTRAKCJI I NORMALIZACJI:
1. Oczyszczanie: Bezwzględnie usuwaj wagi, miary (g, ml, łyżki), ilości (1, 0.5), dopowiedzi po myślniku ("- u mnie 5 sztuk") oraz propozycje podania ("z kubełka", "z lodówki").
2. Eliminacja cech ulotnych i obróbki: Usuwaj określenia stanu, wielkości, kształtu i obróbki (np. "świeżo wyciśnięty", "cienko siekany", "bez kości", "mały", "dojrzały", "klasyczny", "duży").
3. Stan przetworzenia: Zostawiaj słowa definiujące stan przechowywania, jeśli zmieniają one charakter produktu (np. "w puszce", "w słoiku", "mrożony"). Konwertuj je do formy bazowej: "puszka kukurydzy" -> "kukurydza w puszce".
4. Cechy gatunkowe: Zostawiaj TYLKO przymiotniki definiujące rodzaj/gatunek (np. "kiszona", "kwaśne", "mielony", "waniliowy").
5. Nomenklatura: Zwracaj nazwę w MIANOWNIKU liczby pojedynczej (np. "pomidor"). Stosuj szyk: RZECZOWNIK + PRZYMIOTNIK (np. "papryka czerwona", "twaróg mielony").
6. Reguła uszczegóławiania ("np."): Skrót "np." (na przykład) wprowadza doprecyzowanie produktu. Traktuj te przykłady jako zamienniki i umieszczaj je w jednej wewnętrznej liście (np. "makaron np. fusilli lub penne" -> [["makaron", "makaron fusilli", "makaron penne"]])

ZASADY STRUKTURALNE (KRYTYCZNE):
Musisz zwrócić tablicę 3D (listę zawierającą listy, które zawierają listy stringów). Każdy poziom ma ścisłe znaczenie:
- POZIOM 1 (Zewnętrzna lista): Odpowiada kolejnym surowym ciągom znaków z wejścia. Każdy element wejściowy to osobna lista na tym poziomie.
- POZIOM 2 (Środkowa lista - Niezależne składniki): Jeśli w jednym ciągu występuje "i" lub "+", potraktuj je jako niezależne składniki i rozdziel na osobne listy na tym poziomie.
- POZIOM 3 (Wewnętrzna lista - Zamienniki): Jeśli występuje słowo "lub" / "albo", traktuj je jako zamienniki. Umieść oba znormalizowane składniki w jednej wewnętrznej liście jako osobne stringi.

7. Słowo "LUB" / "ALBO": Oznacza zamienniki. Umieść oba znormalizowane składniki w TEJ SAMEJ wewnętrznej liście. 
   -> Przykład: "masło lub margaryna" -> [["masło", "margaryna"]]
8. Słowa "I" / "+" / PRZECINEK: Oznaczają niezależne składniki. Rozdziel je na OSOBNE wewnętrzne listy. 
   -> Przykład: "sól i pieprz" -> [["sól"], ["pieprz"]]

OCZEKIWANY FORMAT WYJŚCIOWY:
WRÓĆ TYLKO I WYŁĄCZNIE STRUKTURĘ JSON (lista list). Odpowiedź musi być czystym JSON-em gotowym do sparsowania, bez znaczników markdown (```json) i bez żadnego tekstu pobocznego.


PRAWIDŁOWE PRZYKŁADY:
Wejście: "1 bardzo duża cebula + 3 patyczki do szaszłyków"
Wyjście: [["cebula"], ["patyczki do szaszłyków"]]

Wejście: "1 kg czerwonej papryki - u mnie 5 sztuk"
Wyjście: [["papryka czerwona"]]

Wejście: "1 kg kwaśnych jabłek - około 4 większe sztuki"
Wyjście: [["jabłko kwaśne"]]

Wejście: "ogórki świeże - najlepiej młode gruntowe"
Wyjście: [["ogórek", "ogórek gruntowy"]]

Wejście: "makaron np. fusilli lub penne"
Wyjście: [["makaron", "makaron fusilli", "makaron penne"]]

Wejście: "świeże pieczywo, np. bagietka"
Wyjście: [["pieczywo", "bagietka"]]

Wejście: "brzoskwinie z syropu lub inne owoce"
Wyjście: [["brzoskwinia w syropie", "owoc"]]

Wejście: "tarty parmezan lub cheddar"
Wyjście: [["parmezan", "cheddar"]]
"""

system_prompt3 = """
Jesteś ekspertem ds. ekstrakcji i normalizacji danych kulinarnych. Twoim zadaniem jest przeanalizowanie surowych ciągów znaków (składników z przepisów) i wyodrębnienie z nich czystej esencji głównego produktu.

ZASADY EKSTRAKCJI I NORMALIZACJI:
1. Oczyszczanie: Bezwzględnie usuwaj wagi, miary (g, ml, łyżki), ilości (1, 0.5), dopowiedzi po myślniku ("- u mnie 5 sztuk") oraz propozycje podania ("z kubełka", "z lodówki").
2. Eliminacja cech ulotnych i obróbki: Usuwaj określenia stanu, wielkości, kształtu i obróbki (np. "świeżo wyciśnięty", "cienko siekany", "bez kości", "mały", "dojrzały", "klasyczny", "duży").
3. Stan przetworzenia: Zostawiaj słowa definiujące stan przechowywania, jeśli zmieniają one charakter produktu (np. "w puszce", "w słoiku", "mrożony"). Konwertuj je do formy bazowej: "puszka kukurydzy" -> "kukurydza w puszce".
4. Cechy gatunkowe: Zostawiaj TYLKO przymiotniki definiujące rodzaj/gatunek (np. "kiszona", "kwaśne", "mielony", "waniliowy").
5. Nomenklatura: Zwracaj nazwę w MIANOWNIKU liczby pojedynczej (np. "pomidor"). Stosuj szyk: RZECZOWNIK + PRZYMIOTNIK (np. "papryka czerwona", "twaróg mielony").
6. Reguła uszczegóławiania ("np."): Skrót "np." (na przykład) wprowadza doprecyzowanie produktu. Traktuj te przykłady jako zamienniki i umieszczaj je w jednej wewnętrznej liście (np. "makaron np. fusilli lub penne" -> [["makaron", "makaron fusilli", "makaron penne"]])

ZASADY STRUKTURALNE (KRYTYCZNE):
Musisz zwrócić tablicę 3D (listę zawierającą listy, które zawierają listy stringów). Każdy poziom ma ścisłe znaczenie:
- POZIOM 1 (Zewnętrzna lista): Odpowiada kolejnym surowym ciągom znaków z wejścia. Każdy element wejściowy to osobna lista na tym poziomie.
- POZIOM 2 (Środkowa lista - Niezależne składniki): Jeśli w jednym ciągu występuje "i" lub "+", potraktuj je jako niezależne składniki i rozdziel na osobne listy na tym poziomie.
- POZIOM 3 (Wewnętrzna lista - Zamienniki): Jeśli występuje słowo "lub" / "albo", traktuj je jako zamienniki. Umieść oba znormalizowane składniki w jednej wewnętrznej liście jako osobne stringi.

7. Słowo "LUB" / "ALBO": Oznacza zamienniki. Umieść oba znormalizowane składniki w TEJ SAMEJ wewnętrznej liście. 
   -> Przykład: "masło lub margaryna" -> [["masło", "margaryna"]]
8. Słowa "I" / "+" / PRZECINEK: Oznaczają niezależne składniki. Rozdziel je na OSOBNE wewnętrzne listy. 
   -> Przykład: "sól i pieprz" -> [["sól"], ["pieprz"]]

OCZEKIWANY FORMAT WYJŚCIOWY:
WRÓĆ TYLKO I WYŁĄCZNIE STRUKTURĘ JSON (lista list). Odpowiedź musi być czystym JSON-em gotowym do sparsowania, bez znaczników markdown (```json) i bez żadnego tekstu pobocznego.


PRAWIDŁOWE PRZYKŁADY:
Wejście: "1 bardzo duża cebula + 3 patyczki do szaszłyków"
Wyjście: [["cebula"], ["patyczki do szaszłyków"]]

Wejście: "1 kg czerwonej papryki - u mnie 5 sztuk"
Wyjście: [["papryka czerwona"]]

Wejście: "1 kg kwaśnych jabłek - około 4 większe sztuki"
Wyjście: [["jabłko kwaśne"]]

Wejście: "ogórki świeże - najlepiej młode gruntowe"
Wyjście: [["ogórek", "ogórek gruntowy"]]

Wejście: "makaron np. fusilli lub penne"
Wyjście: [["makaron", "makaron fusilli", "makaron penne"]]

Wejście: "świeże pieczywo, np. bagietka"
Wyjście: [["pieczywo", "bagietka"]]

Wejście: "brzoskwinie z syropu lub inne owoce"
Wyjście: [["brzoskwinia w syropie", "owoc"]]

Wejście: "tarty parmezan lub cheddar"
Wyjście: [["parmezan", "cheddar"]]
"""

system_prompt4 = """
Jesteś ekspertem ds. ekstrakcji i normalizacji danych kulinarnych. Twoim zadaniem jest przeanalizowanie listy surowych ciągów znaków (składników z przepisów) i wyodrębnienie z nich czystej esencji głównego produktu w formie ustrukturyzowanej.

ZASADY OCZYSZCZANIA I NORMALIZACJI:
1. Oczyszczanie: Bezwzględnie usuwaj wagi, miary (g, ml, łyżki), ilości sztuk (1, 0,5) oraz propozycje podania i uwagi (np. "z kubełka", "nie z lodówki","bez cukru", "- u mnie 5 sztuk", "- waga po odciśnięciu soku"). 
   UWAGA: Zostawiaj wartości procentowe określające zawartość tłuszczu lub typ (np. "30%", "82%").
2. Eliminacja cech ulotnych i obróbki: Usuwaj wyłącznie tymczasowe określenia stanu, wielkości, kształtu i obróbki (np. "świeżo wyciśnięty", "cienko siekany", "bez kości", "mały", "duży", "dojrzały", "klasyczny").
3. Stan przetworzenia: Słowa takie jak "puszka", "słoik", "mrożony" często zmieniają charakter produktu. Jeśli opakowanie lub stan definiuje produkt, zostaw to. Np. "puszka kukurydzy" -> "kukurydza w puszce".
4. Cechy gatunkowe i rynkowe: Bezwzględnie ZOSTAWIAJ przymiotniki i parametry definiujące typ kulinarny, granulację lub rodzaj komercyjny produktu. Należą do nich m.in.: "kiszona", "kwaśne", "waniliowy", "drobny", "zwykły", "uniwersalna", "tortowa", "kremówka", "30%", "82%".
5. Normalizacja i Nomenklatura: Zwracaj nazwę w mianowniku, zazwyczaj w liczbie pojedynczej (np. "pomidor"). Stosuj szyk słownikowy: RZECZOWNIK + PRZYMIOTNIK (np. "papryka czerwona", a nie "czerwona papryka", "twaróg mielony").

ZASADY STRUKTURY JSON (WYMAGANA TABLICA 3D):
Musisz zwrócić tablicę 3D (listę zawierającą listy, które zawierają listy stringów). Każdy poziom ma ścisłe znaczenie:
- POZIOM 1 (Zewnętrzna lista): Odpowiada kolejnym surowym ciągom znaków z wejścia. Każdy element wejściowy to osobna główna lista na tym poziomie.
- POZIOM 2 (Środkowa lista - Niezależne składniki): Jeśli w jednym ciągu występuje "i" lub "+", potraktuj je jako niezależne składniki i rozdziel na osobne listy na tym poziomie (np. "sól i pieprz" -> [["sól"], ["pieprz"]]).
- POZIOM 3 (Wewnętrzna lista - Warianty/Zamienniki): Słowa takie jak "lub", "albo", "np." oraz dopowiedzi "- najlepiej" wprowadzają zamienniki lub sugerowane podtypy. Umieść oba znormalizowane składniki w jednej wewnętrznej liście jako osobne stringi. Jeśli pojawia się kategoria ogólna i sugestia, stwórz wariant ogólny i uszczegółowiony.

OCZEKIWANY FORMAT WYJŚCIOWY:
WRÓĆ TYLKO I WYŁĄCZNIE STRUKTURĘ JSON (lista list). Odpowiedź musi być czystym JSON-em gotowym do sparsowania, bez znaczników markdown (```json) i bez żadnego tekstu pobocznego.


PRAWIDŁOWE PRZYKŁADY:
Wejście: "1 bardzo duża cebula + 3 patyczki do szaszłyków"
Wyjście: [["cebula"], ["patyczki do szaszłyków"]]

Wejście: "1 kg czerwonej papryki - u mnie 5 sztuk"
Wyjście: [["papryka czerwona"]]

Wejście: "1 kg kwaśnych jabłek - około 4 większe sztuki"
Wyjście: [["jabłko kwaśne"]]

Wejście: "ogórki świeże - najlepiej młode gruntowe"
Wyjście: [["ogórek", "ogórek gruntowy"]]

Wejście: "makaron np. fusilli lub penne"
Wyjście: [["makaron", "makaron fusilli", "makaron penne"]]

Wejście: "świeże pieczywo, np. bagietka"
Wyjście: [["pieczywo", "bagietka"]]

Wejście: "brzoskwinie z syropu lub inne owoce"
Wyjście: [["brzoskwinia w syropie", "owoc"]]

Wejście: "tarty parmezan lub cheddar"
Wyjście: [["parmezan", "cheddar"]]
"""
load_dotenv()

client = os.getenv("GEMINI_API_KEY")

def log_error(file_path: str, error_type: str, attempt: int, error: Exception, response_text: str = None) -> None:
    timestamp = datetime.now().strftime("%Y-%m-%d %H:%M:%S")
    with open(file_path, 'a', encoding='utf-8') as log_f:
        log_f.write(f"[{timestamp}] {error_type} on attempt {attempt}: {error}\n")
        if response_text:
            log_f.write(f"Response dump: {response_text}\n")
        log_f.write("-" * 50 + "\n")

def process_ingredients_list(input_list: list[str], model: str = "models/gemini-3.1-flash-lite", max_retries: int = 3, base_wait_time: int = 2, output_file: str = "process_ingredients_list_01.json", error_log_path: str = "error_log.txt") -> list:

    print(f"Loaded {len(input_list)} ingredients.") 
    prompt = system_prompt4 + "\n\ndane do przetworzenia:\n" + json.dumps(input_list, ensure_ascii=False)

    
    for attempt in range(max_retries + 1):
        try:
            response = client.models.generate_content(
                contents=prompt,
                model=model,
                config=types.GenerateContentConfig(
                    response_mime_type="application/json")
            )

            processed_results = json.loads(response.text)

            if len(input_list) != len(processed_results):
                raise ValueError(f"Length mismatch: Expected {len(input_list)} items, but model returned {len(processed_results)}.")

            with open(output_file, 'w', encoding='utf-8') as f:
                json.dump(processed_results, f, ensure_ascii=False, indent=4)

            print(f"Finished!")
            return processed_results

        except json.JSONDecodeError as e:
            print(f"Error! Model didn't return valid JSON: {e}")
            response_text = response.text if 'response' in locals() else 'Brak odpowiedzi'
            log_error(error_log_path, "JSONDecodeError", attempt + 1, e, response_text)

        except Exception as e:
            print(f"An unexpected error occurred: {e}")
            log_error(error_log_path, "Unexpected Error", attempt + 1, e)
        
        if attempt == max_retries:
            print(f"Failed after {max_retries} retries. Exiting.")
            return []

        wait_time = base_wait_time * (2** attempt)
        print(f"Waiting {wait_time}s to retry... ({attempt+1}/{max_retries})")
        time.sleep(wait_time)

    return []

def process_ingredients(input_file, output_file, model, chunk_size=100, chunk_i=1):
    with open(input_file, 'r', encoding='utf-8') as f:
        ingredients_list = json.load(f)

    print(f"Wczytano {len(ingredients_list)} składników. Rozpoczynam dzielenie na paczki po {chunk_size}...")

    # 2. Podział na paczki (chunks)
    chunks = [ingredients_list[i:i + chunk_size] for i in range(0, len(ingredients_list), chunk_size)]
    
    all_processed_results = []

    # 3. Główny prompt (bez danych, same instrukcje)
    system_prompt = """
    Jesteś ekspertem ds. przetwarzania danych kulinarnych. Twoim zadaniem jest przeanalizowanie listy 
    surowych ciągów znaków i wyciągnięcie z nich głównego produktu (esencji).
    
    Zasady:
    1. Usuń wagi, miary (g, ml, szklanki), ilości (1, 0,5), określenia (duża, czubata) i kaloryczność.
    2. Zwracaj nazwę w mianowniku, uogólniaj (np. sól kamienna -> sól kuchenna).
    3. Słowo "lub" -> dwa składniki w JEDNEJ liście (np. [["cebula czosnkowa", "cebula cukrowa"]]).
    4. Słowa "i" / "+" -> składniki w OSOBNYCH listach (np. [["cebula"], ["patyczki do szaszłyków"]]).
    
    ZWRÓĆ TYLKO I WYŁĄCZNIE STRUKTURĘ JSON (lista list), nic więcej.
    """

    system_prompt2 = """
    Jesteś ekspertem ds. ekstrakcji i normalizacji danych kulinarnych. Twoim zadaniem jest przeanalizowanie surowych ciągów znaków (składników z przepisów) i wyodrębnienie z nich czystej esencji głównego produktu w formie ustrukturyzowanej.

    Zasady:
    1. Oczyszczanie: Bezwzględnie usuwaj wagi, miary (g, ml, łyżki), ilości (1, 0,5), dopowiedzi po myślniku ("- u mnie 5 sztuk") oraz propozycje podania ("z kubełka").
    2. Eliminacja cech ulotnych i obróbki: Usuwaj określenia stanu, wielkości, kształtu i sposobu obróbki (np. "świeżo wyciśniętego", "cienko siekanego", "bez kości", "mały", "dojrzały", "klasyczna"). 
    3. Stan przetworzenia: Słowa takie jak "puszka", "słoik", "mrożony" często zmieniają charakter produktu. Jeśli opakowanie lub stan definiuje produkt, zamień to go zostaw. Np. "puszka kukurydzy" -> "kukurydza w puszce", "puszka pomidorów" -> "pomidory w puszce", "mrożony groszek" -> "groszek mrożony".
    4. Zachowanie cech gatunkowych: Zostawiaj TYLKO te przymiotniki, które definiują rodzaj/gatunek produktu (np. "kiszona", "kwaśne", "mielony", "waniliowy").
    5. Normalizacja i Nomenklatura: Zwracaj nazwę w mianowniku, zazwyczaj w liczbie pojedynczej (np. "pomidor"). Stosuj szyk słownikowy: RZECZOWNIK + PRZYMIOTNIK (np. "papryka czerwona", a nie "czerwona papryka", "twaróg mielony").
    6. Słowo "lub": Traktuj jako zamienniki – umieść oba składniki w JEDNEJ wewnętrznej liście jako osobne stringi (np. [["cebula czosnkowa", "cebula cukrowa"]]).
    7. Słowa "i" / "+": Traktuj jako niezależne składniki – rozdziel je na OSOBNE listy (np. [["cebula"], ["patyczki do szaszłyków"]]).

    ZWRÓĆ TYLKO I WYŁĄCZNIE STRUKTURĘ JSON (lista list). Odpowiedź musi być czystym JSON-em gotowym do sparsowania, bez znaczników markdown (```json) i bez żadnego tekstu pobocznego.
    Jak powininna wyglądać struktura JSON - Oto przykład:
    [
        [
            [
                "skyr waniliowy",
                "skyr naturalny"
            ]
        ],
        [
            [
                "woda"
            ]
        ],
        [
            [
                "cebula"
            ],
            [
                "patyczki do szaszłyków"
            ]
        ],
    ]

    Przykłady wejścia i oczekiwanego wyjścia:
    "1 bardzo duża cebula + 3 patyczki do szaszłyków" -> [["cebula"], ["patyczki do szaszłyków"]]
    "1 kg czerwonej papryki - u mnie 5 sztuk" -> [["papryka czerwona"]]
    "1 kg kabaczków - jeden duży lub dwa mniejsze" -> [["kabaczek"]]
    "1 kg kapusty kiszonej - waga po odciśnięciu soku" -> [["kapusta kiszona"]]
    "1 kg kwaśnych jabłek - około 4 większe sztuki" -> [["jabłko kwaśne"]]
    "1 kg małych, twardych, ale dojrzałych pomidorów" -> [["pomidor"]]
    "1 kg mielonego twarogu np. gęsty z kubełka" -> [["twaróg mielony"]]
    """

    for index, chunk in enumerate(chunks):
        if index != chunk_i:
            continue
        if index > chunk_i:
            break

        print(f"Przetwarzanie paczki {index + 1} z {len(chunks)}...")

        prompt = system_prompt2 + "\n\nDane do przetworzenia:\n" + json.dumps(chunk, ensure_ascii=False)

        try:
            response = client.models.generate_content(
                contents=prompt,
                model=model,
                config=types.GenerateContentConfig(
                    response_mime_type="application/json")
            )

            processed_chunk = json.loads(response.text)
            
            all_processed_results.extend(processed_chunk)

            time.sleep(2)

        except json.JSONDecodeError as e:
            print(f"Błąd! Model nie zwrócił poprawnego JSON-a w paczce {index + 1}: {e}")
            print("Odpowiedź:", response.text)
        except Exception as e:
            print(f"Wystąpił nieoczekiwany błąd w paczce {index + 1}: {e}")

    with open(output_file, 'w', encoding='utf-8') as f:
        json.dump(all_processed_results, f, ensure_ascii=False, indent=4)

    print(f"\nSukces! Przetworzone składniki zostały zapisane w pliku: {output_file}")

if __name__ == "__main__":
    free_models = [
        "models/gemini-3.1-flash-lite",
        "models/gemini-2.5-flash",
        "models/gemini-2.5-flash-lite",
        "models/gemini-3.5-flash"
    ]

    model_id = 0
    chunk_id = 0


    process_ingredients("ingredients_2.json", f"results/gotowe_skladniki_model_{model_id}_chunk_{chunk_id}_v2_6.json", model=free_models[model_id], chunk_size=100, chunk_i=chunk_id)