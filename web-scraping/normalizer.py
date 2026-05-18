import re
import spacy
from pathlib import Path

try:
    model = "pl_core_news_sm"
    nlp = spacy.load(model)
except OSError:
    print("[!] SpaCy model missing. Download it using the terminal command:")
    print(f"    python -m spacy download {model}")
    exit()

class IngredientNormalizer:
    def __init__(self):
        self.preview = False
        self.blacklist = {
            "szklanka", "łyżka", "łyżeczka", "ml", "l", "g", "kg", "gram", "litr", "mililitr",
            "pęczek", "garść", "sztuka", "ząbek", "opakowanie", "saszetka", "tabliczka", "kostka",
            "plaster", "plasterek", "puszka", "słoik", "słoiczek", "kropla", "kawałek", "odrobina", 
            "szczypta", "porcja", "gałka", "kieliszek", "kartonik", "kubełek", "arkusz", "cm", "x",
            "duży", "bardzo", "mały", "mini", "spory", "średni", "młody", "świeży", "dojrzały", 
            "klasyczny", "zwykły", "pełny", "płaski", "czubaty", "gorący", "ciepły", "lekki", "zimny", 
            "schłodzony", "miękki", "twardy", "ulubiony", "ewentualny", "prawdziwy", "dobry", "dowolny", 
            "inny", "tłusty", "półtłusty", "chudy", "gruby", "cienki", "surowy", "jasny", "ciemny",
            "posiekany", "siekany", "tarty", "starty", "zmielony", "mielony", "ugotowany", 
            "pieczony", "pokrojony", "roztopiony", "przestudzony", "wyciśnięty", "otarty", "odsączony",
            "suszony", "prażony", "obrany", "krojony", "mrożony", "parzony", "wędzony", "gotowany",
            "około", "mniej", "więcej", "niecały", "ponad", "minimum", "maksymalnie", "smak", 
            "temperatura", "pokojowa", "lodówka", "waga", "cały", "nie", "za", "lub", "albo", "np", 
            "czy", "też", "tylko", "nawet", "jeszcze", "oraz", "wraz", "podanie", "dekoracja", 
            "smażenie", "pieczenie", "posypanie", "oprószenie", "pominąć", "pominięcie", "obtoczenie", 
            "dodatek", "propozycja", "opcja", "wersja", "szt", "ugotowanie", "rozbicie", "najlepiej",
            "pomieszczenie", "wielkość", "temperatura", "czubat", "dozować", "główka", "jakość", "świeżo", "tarta",
            "płat", "spór", "żółta", "łyżeczki", "cienko", "część", "minia"
        }
        
        self.synonym_map = {
            "cukier wanilinowy": "cukier waniliowy",
            "oliwa z oliwek": "oliwa",
            "mleczko kokosowe": "mleko kokosowe",
            "ekstrakt waniliowy": "ekstrakt z wanilii",
            "pasta waniliowa": "ekstrakt z wanilii",
            "natka": "natka pietruszki",
            "szczypior": "szczypiorek",
            "pomidorki": "pomidor",
            "pomidory": "pomidor",
            "buraczki": "burak",
            "żółtka": "żółtko",
            "białka": "białko",
            "jajka": "jajko",
            "gorszku" : "gorszek"
        }
        

        self.lemma_fix = {
            "ziel" : "ziele",
            "wiórek" : "wiórki",
            "patyczka" : "patyczki",
            "rzodkw" : "rzodkiewka",
            "serk" : "serek",
            "korzenie" : "korzeń",
            "lasko" : "laska",
            "cebuli" : "cebula",
            "fasol" : "fasola",
            "puszk" : "puszka",
            "drożdżyć" : "drożdże",
            "budyć" : "budyń",
            "maślanek" : "maślanka",
            "octu" : "ocet",
            "ryżu" : "ryż",
            "wiórk" : "wiórki",
            "śmietany" : "śmietana",
            "śmietać" : "śmietana",
            "śmietanki" : "śmietanka",
            "ząbka" : "żabek",
            "pieczywać" : "pieczywo",
            "gorszku" : "gorszek",
            "rukoleć" : "rukola",
            "sero" : "ser",
            "serać" : "ser",
            "owocu" : "owoc",
            "łodyg" : "łodyga",
            "łososio" : "łosoś",
            "kaszy" : "kasza",
            "serka" : "serek",
            "dżemu" : "dżem",
            "marmolad" : "marmolada",
            "budyni" : "budyń",
            "listka" : "listek"
        }

        self.noun_fix = {
            "skyr", "cukinia", "banan", "banany", "imbir", "kakao", "śmietany", "śmietać","śmietanki","pasta", "pieczywać", "sero"
        }
        self.adj_fix = {
            "laurowe": "laurowy",
            "pszennej" : "pszenna",
            "kamiennej" : "kamienna",
        }
        
        self.split_and = re.compile(r'\s+i\s+|\s+oraz\s+|\s*\+\s*')
        self.split_or = re.compile(r'\s+lub\s+|\s+albo\s+|\s+np\.?\s*')

    def apply_exception_rules(self, text):
        text = re.sub(r'\(.*?\)', '', text)
        prefixes = r'^(do podania|dekoracja/?dodatki|dodatki|ewentualne dodatki|przyprawy i zioła|przyprawy|zioła i przyprawy|zioła|do smażenia|opcjonalnie|ewentualnie|do wyboru):?\s*'
        text = re.sub(prefixes, '', text, flags=re.IGNORECASE)
        text = re.sub(r'\s*\bbez\b.*$', '', text, flags=re.IGNORECASE)
        text = re.sub(r'\d+(?:[.,/]\d+)?(?:\s*-\s*\d+(?:[.,/]\d+)?)?\s*', '', text)
        text = re.sub(r'-.*$', '', text)
        text = re.sub(r'''[*\\/'"]''', '', text)
        # text = re.sub(r'\d+(?:[.,/]\d+)?\s*', '', text)
        text = re.sub(r'\s+', ' ', text).strip()
        return text.strip()

    def clean_single_ingredient(self, text):
        if not text: 
            return None
            
        doc = nlp(text)
        clean_words = []
        
        for token in doc:
            lemma = token.lemma_.lower()
            if self.preview:
                print(f"{lemma} ")
            if lemma not in self.noun_fix and (token.pos_ != 'NOUN' or lemma in self.blacklist):
                continue

            if lemma in self.lemma_fix:
                lemma = self.lemma_fix[lemma]

            noun = lemma
            noun_with_adj = lemma
            noun_with_adp = lemma

            # if token.i > 0:
            #     previous_token = doc[token.i - 1]
            #     if previous_token.pos_ == "ADJ":
            #         adj = previous_token.text.lower()
            #         if adj in self.adj_fix:
            #             adj = self.adj_fix[adj]
            #         noun_with_adj = adj + " " + noun_with_adj

            if token.i < len(doc) - 1:
                next_token = doc[token.i + 1]
                if next_token.pos_ == "ADJ":
                    adj = next_token.text.lower()
                    if adj in self.adj_fix:
                        adj = self.adj_fix[adj]
                    noun_with_adj = noun_with_adj + " " + adj
                if next_token.pos_ == "NOUN":
                    noun_with_adj = noun_with_adj + " " + next_token.text.lower() 
                    

            if token.i + 2 < len(doc):
                next_token = doc[token.i + 1]
                after_next_token = doc[token.i + 2]
                
                if next_token.pos_ == "ADP":
                    noun_with_adp = noun_with_adp + " " + next_token.text.lower() 
                    noun_with_adp = noun_with_adp + " " + after_next_token.text.lower() 
            
            
            clean_words.append(noun)
            if (noun_with_adj != noun):
                clean_words.append(noun_with_adj)
            if (noun_with_adp != noun):
                clean_words.append(noun_with_adp)
            break
        
        
        result = clean_words
        for i, word in enumerate(result):
            if word in self.synonym_map:
                result[i] = self.synonym_map[word]

        return result if result else None

    def normalize(self, raw_text, preview=False):
        raw_text = raw_text.lower()
        clean_text = self.apply_exception_rules(raw_text)

        if preview:
            print(clean_text)
        
        if not clean_text:
            return []
            
        fragments_and = self.split_and.split(clean_text)
        result = []       
        split_result = []
        
        for fragment in fragments_and:
            fragments_or = self.split_or.split(fragment)
            split_result.append(fragments_or)

            cleaned_or = []
            
            for alt in fragments_or:
                cleaned_list = self.clean_single_ingredient(alt)

                if cleaned_list is None:
                    continue

                for cleaned in cleaned_list:
                    if cleaned and cleaned not in cleaned_or:
                        cleaned_or.append(cleaned)
                    
            if cleaned_or:
                result.append(cleaned_or)
                
        if preview:
            print(split_result)
        return result
