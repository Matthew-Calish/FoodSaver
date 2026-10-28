# FoodSaver

Foodsaver to nowoczesna aplikacja mobilna stworzona w duchu idei Zero Waste. Pomaga użytkownikom efektywnie zarządzać domowymi zapasami żywności, kontrolować daty ważności produktów oraz odkrywać nowe przepisy kulinarne na podstawie tego, co aktualnie znajduje się w ich lodówce.

# Zespół
- Kamil Chlebiej
- Mateusz Kalisz
- Patryk Kusper

# Założenia projektowe
1. Aplikacja mobilna przechowująca informacje o posiadanych produktach spożywczych 

2. Powiadamianie o zbliżającym się końcu terminie ważności danego produktu 

3. Dodawanie produktów do wirtualnej spiżarni poprzez skanowanie ich aparatem telefonu – wykrywanie, rozpoznawanie i klasyfikowanie 

# Plan realizacji
- Utworzenie głównych elementów aplikacji 

- Wykorzystanie datasetu w celu wytrenowania modelu 

- Dodanie modułu odpowiedzialnego za skanowanie produktów 

- Integracja aplikacji z modułem skanowania. 

# Dataset
- https://universe.roboflow.com/michael-ringer/pantry-tjufh 
<!-- # Analiza MoSCoW
### Must Have
- Ręczne dodawanie produktu z wyborem daty ważności
- Wysyłanie powiadomień o zbliżającym się końcu daty ważności
- Propozycje przepisów
- Lista wszystkich dodanych produktów posortowanych po najkrótszej dacie ważności
- Zarządzanie produktami (usuwanie, edycja)
### Should Have
- Skanowanie paragonów (OCR)
- Konfiguracja powiadomień
- eksport i import przepisów
### Could Have
- Statystki (ile jedzenia zostało uratowane)
### Won't Have
- Funkcje społiecznościowe (znajomi, udostępnianie ugotowanych dań na swoim profilu) -->

# Analiza MoSCoW
### Must have: 

- Ręczne dodawanie produktu z wyborem daty ważności 

- Skanowanie produktów w celu ich automatycznej detekcji, rozpoznania i dodania do bazy 

- Wysyłanie powiadomień o zbliżającym się końcu daty ważności 

- Wyświetlanie wszystkich produktów w bazie 

- Zarządzanie produktami (usuwanie, edycja) 

### Should have: 

- Propozycje przepisów na bazie posiadanych produktów 

- Konfiguracja powiadomień 

- eksport i import przepisów 

### Could Have: 

- Skanowanie paragonów (OCR) 

- Statystki żwyności 

### Won't Have: 

- Funkcje społecznościowe (znajomi, udostępnianie swoich produktów innym domownikom)  

<!-- # Diagram przypadków użycia
[Diagram](https://drive.google.com/file/d/1JdHCj8W3XwfKXEae4G97gfSRQZvGuAv9/view?usp=drive_link)

# Koncepcja wizualna aplikacji
[Figma](https://www.figma.com/design/jXnzTljSGhO3NrrnNabjv5/FoodSaver?node-id=0-1&t=vtYVs7qHf3augcY6-1)

# Wymagania funkcjonalne i niefunkcjonalne
### Wymagania funkcjonalne
1. Ręczne dodawanie produktu

    Użytkownik może dodać produkt do listy, podając jego nazwę oraz datę ważności. 

2. Lista produktów

    System wyświetla wszystkie dodane produkty posortowane rosnąco według daty ważności — produkty kończące się najwcześniej są na górze listy.

3. Edycja i usuwanie produktów

    Użytkownik może edytować dane dowolnego produktu (nazwę, datę ważności) oraz go usunąć. Usunięcie wymaga potwierdzenia.

4. Powiadomienia o dacie ważności

    System wysyła powiadomienie push, gdy data ważności produktu zbliża się do końca. Domyślny próg to 2 dni przed upływem terminu. Powiadomienie zawiera nazwę produktu i datę ważności.

5. Konfiguracja powiadomień

    Użytkownik może zmienić próg czasowy powiadomień (np. 1, 3 lub 7 dni przed terminem) oraz godzinę ich wysyłania.

6. Baza przepisów

    Aplikacja posiada bazę przepisów kulinarnych zasilaną metodą web scrapingu z zewnętrznych serwisów. Każdy przepis zawiera tytuł, listę składników, kroki przygotowania

7. Propozycje przepisów

    System proponuje przepisy na podstawie produktów aktualnie dostępnych u użytkownika, priorytetyzując te z najkrótszą datą ważności. Co najmniej 50% składników proponowanego przepisu powinno pokrywać się z posiadanymi produktami.

8. Skanowanie paragonów (OCR)

    Użytkownik może sfotografować paragon, a aplikacja automatycznie rozpoznaje nazwy produktów i proponuje ich dodanie do listy. Użytkownik może edytować wyniki przed zapisaniem.

9. Eksport i import przepisów

    Użytkownik może eksportować przepisy do pliku (np. PDF) oraz importować przepisy z pliku.

10. Statystyki

    Aplikacja śledzi i wyświetla statystyki uratowanej żywności: liczbę produktów wykorzystanych przed upływem terminu, szacowaną wartość finansową.

### Opis klas i metod

#### Klasa MyApp
Główny widżet aplikacji. Konfiguruje MaterialApp, ustawia główny motyw, polską lokalizację oraz definiuje RootScreen jako ekran startowy.

#### Klasa RootScreen
Główny ekran z BottomNavigationBar.

#### Klasa FoodViewModel
Zarządza stanem i logiką biznesową dla produktów spożywczych.

- _initAndLoadFoods(): Inicjalizuje bazę danych i ładuje listę produktów.

- addOrUpdateFood() / deleteFood(): Dodaje, aktualizuje lub usuwa produkt z bazy.

- takePicture() / saveImageLocally(): Odpowiada za zrobienie zdjęcia aparatem i zapisanie go w pamięci urządzenia.

- checkAndSetCategory(): Dopasowuje wpisaną przez użytkownika kategorię do predefiniowanej listy.

- getProgressColor(): Zwraca odpowiedni kolor (zielony, żółty, czerwony) na podstawie liczby dni pozostałych do końca terminu ważności.

- goToAddEditFoodScreen(): Obsługuje płynną nawigację z animacją do ekranu dodawania/edycji.

#### Klasa FoodScreen
Ekran wyświetlający listę produktów.

- _buildContent(): Logika warunkowa wyświetlająca wskaźnik ładowania, komunikaty o błędach, pusty stan lub docelową listę produktów (używając FoodItemCard).

- _buildTopMenu(): Wyświetla pasek z przyciskami do filtrowania i sortowania 

#### Klasa AddEditFoodScreen
Ekran służący do dodawania nowego lub edycji istniejącego produktu.

- _categorySelector(): Pole tekstowe z autouzupełnianiem kategorii 

- _dateSelectorsRow() / _selectDate(): Interfejs i logika do otwierania kalendarza i wyboru daty zakupu oraz terminu ważności.

- _imagePicker(): Widżet wyświetlający wybrane zdjęcie, domyślną grafikę kategorii lub przycisk do otwarcia aparatu.

- _saveButton(): Waliduje formularz i wywołuje zapis danych w FoodViewModel.

#### Klasa FoodItemCard
Widżet reprezentujący pojedynczy produkt na liście. Wzbogacony o wskaźnik paska postępu terminu ważności.

- _actionButtons(): Przyciski akcji (edycja, usuwanie) na karcie.

- _expirationStamp(): Znacznik wyświetlany, gdy produkt jest po terminie ważności.

#### Klasa DataBase
Klasa wykorzystująca wzorzec Singleton, służąca do zarządzania lokalną bazą danych SQLite.

- initializeDB(): Inicjalizacja bazy

- closeDB(): Zamyka połączenie z bazą danych

- _createDatabase(): Wykonuje zapytanie SQL tworzące tabelę na podstawie schematu zdefiniowanego w FoodFields.

- insertFood(): Dodaje nowy produkt do bazy danych. 

- retrieveFood(): Pobiera wszystkie rekordy z bazy i mapuje je na listę obiektów FoodItem.

- deleteFood(): Usuwa produkt z tabeli na podstawie jego unikalnego id.

- updateFood(): Aktualizuje dane wskazanego produktu w bazie danych.

#### Klasa FoodFields
Klasa pełniąca funkcję słownika ze stałymi 


#### Klasa FoodItem
Główny model danych reprezentujący pojedynczy produkt spożywczy w aplikacji.

- daysLeft (getter): Oblicza i zwraca różnicę w dniach między dzisiejszą datą a datą przydatności do spożycia.

- isExpired (getter): Zwraca wartość true, jeśli daysLeft jest mniejsze od zera (produkt jest po terminie).

- formattedExpirationDate (getter): Formatuje datę ważności do czytelnego tekstu w formacie DD.MM.YYYY.

- remainingLifePercentage (getter): Oblicza ułamek (od 0.0 do 1.0) określający, jaki procent "życia" produktu pozostał od daty dodania do daty ważności, co jest wykorzystywane do renderowania paska postępu.

- fromMap() / toMap(): Metody serializacji i deserializacji. Konwertują surowe dane pobrane z bazy SQLite (Map) na obiekt FoodItem oraz odwrotnie – z obiektu na Map podczas zapisu.


### Wymagania niefunkcjonalne
1. Trwałość danych

    Dane użytkownika są trwale zapisywane lokalnie i nie są tracone po zamknięciu ani restarcie aplikacji.

2. Powiadomienia offline

    Powiadomienia są dostarczane niezależnie od połączenia z Internetem.

3. Działanie bez konta

    Aplikacja nie wymaga rejestracji. Wszystkie funkcje podstawowe działają bez konta użytkownika i bez połączenia z Internetem.

4. Zgodność z platformami

    Aplikacja działa na Androidzie i na iOS

# Testy 
![testy](https://i.imgur.com/07eJWn1.png)

# Raport ze stosowania metodologii programowania zwinnego
### Tablica kanban

Praca była organizowana na tablicy Kanban w GitHub Projects z podziałem na trzy kolumny: Todo, In Progress i Done. Każde zadanie było reprezentowane jako osobny element tablicy powiązany z odpowiednim issue. 

#### Tydzień 1

![tablica kanban 1](https://i.imgur.com/5Doq6oi.png)

#### Tydzień 2

![tablica kanban 2](https://i.imgur.com/YZVHdUD.png)

#### Tydzień 3/4
![tablica kanban 3](https://i.imgur.com/fCUHfkc.png)

### Tydzień 5
![tablica kanban 4](https://i.imgur.com/Av09ATC.png)

### Tydzień 6
![tablica kanban 5](https://i.imgur.com/qNJaSM9.png)

### Tydzień 7
![tablica kanban 6](https://imgur.com/MoloTHQ.png) -->
