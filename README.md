# Foodsaver

Foodsaver to nowoczesna aplikacja mobilna stworzona w duchu idei Zero Waste. Pomaga użytkownikom efektywnie zarządzać domowymi zapasami żywności, kontrolować daty ważności produktów oraz odkrywać nowe przepisy kulinarne na podstawie tego, co aktualnie znajduje się w ich lodówce.

# Analiza MoSCoW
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
- Funkcje społecznościowe (znajomi, udostępnianie ugotowanych dań na swoim profilu)

# Diagram przypadków użycia
[Diagram](https://drive.google.com/file/d/1JdHCj8W3XwfKXEae4G97gfSRQZvGuAv9/view?usp=drive_link)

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

### Wymagania niefunkcjonalne
1. Trwałość danych

    Dane użytkownika są trwale zapisywane lokalnie i nie są tracone po zamknięciu ani restarcie aplikacji.

2. Powiadomienia offline

    Powiadomienia są dostarczane niezależnie od połączenia z Internetem.

3. Działanie bez konta

    Aplikacja nie wymaga rejestracji. Wszystkie funkcje podstawowe działają bez konta użytkownika i bez połączenia z Internetem.

4. Zgodność z platformami

    Aplikacja działa na Androidzie i na iOS

# Raport ze stosowania metodologii programowania zwinnego
### Tablica kanban

Praca była organizowana na tablicy Kanban w GitHub Projects z podziałem na trzy kolumny: Todo, In Progress i Done. Każde zadanie było reprezentowane jako osobny element tablicy powiązany z odpowiednim issue. 

![tablica kanban](https://i.imgur.com/5Doq6oi.png)

### Activity Report

Do tworzenia codziennych raportów wykorzystano [Activity Report](https://github.com/marketplace/actions/activity-report)

```yaml
name: Activity Report
on:
  schedule:
    - cron: 0 8 * * *

permissions:
  issues: write
  
jobs:
  run:
    runs-on: ubuntu-latest
    steps:
      - uses: wow-actions/activity-report@v1.1.2
        with:
          GITHUB_TOKEN: ${{ secrets.GITHUB_TOKEN }}
```
