<div align="center">
  <img src="assets/drawable/logo/food_saver_logo.png" alt="FoodSaver Logo" width="110" />

  # FoodSaver

  **Smart Pantry Management, AI Product Recognition & Zero-Waste Recipe Companion**

  [![Flutter](https://img.shields.io/badge/Flutter-Cross--Platform-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
  [![Dart](https://img.shields.io/badge/Dart-3.11+-0175C2?logo=dart&logoColor=white)](https://dart.dev)
  [![SQLite](https://img.shields.io/badge/SQLite-Offline--First-003B57?logo=sqlite&logoColor=white)](https://pub.dev/packages/sqflite)
  [![Firebase](https://img.shields.io/badge/Cloud_Firestore-Recipes-FFCA28?logo=firebase&logoColor=black)](https://firebase.google.com/docs/firestore)
  [![TensorFlow Lite](https://img.shields.io/badge/TFLite-On--Device_CV-FF6F00?logo=tensorflow&logoColor=white)](https://pub.dev/packages/tflite_flutter)
  [![Tests](https://img.shields.io/badge/Tests-flutter__test_%2B_mocktail-2E7D32)](#testing)
</div>

---

## Overview

**FoodSaver** is a cross-platform mobile application (**Android & iOS**) built with **Flutter** and **Dart** to help households reduce food waste through effortless pantry tracking and intelligent meal planning.

Users store their groceries in an **offline-first local SQLite database**, track remaining shelf life visually, and receive **configurable local push notifications** before items expire - no user account or internet connection required. When deciding what to cook, FoodSaver matches the user's current pantry inventory against a **Firebase Cloud Firestore** recipe catalog (populated via an automated Python scraping and LLM-assisted ingredient normalization pipeline), highlighting both **direct ingredient matches** and **valid culinary substitutes**.

The project is actively expanding with **real-time on-device Computer Vision**: users can point their phone camera at groceries to automatically detect and queue multiple products in a single scanning session, reducing manual input to simply picking an expiration date.

---

## Screenshots

| My Pantry | Live AI Scanner | Batch Add Wizard | Recipe Matching | Recipe Details |
|:---:|:---:|:---:|:---:|:---:|
| <img src="docs/screenshots/pantry.jpg" alt="My Pantry" width="155" /> | <img src="docs/screenshots/scanner.jpg" alt="Live AI Scanner" width="155" /> | <img src="docs/screenshots/add_food.jpg" alt="Batch Add Wizard" width="155" /> | <img src="docs/screenshots/recipes.jpg" alt="Recipe Matching" width="155" /> | <img src="docs/screenshots/recipe_details.jpg" alt="Recipe Details" width="155" /> |

---

## Key Features

- **Offline-First Smart Pantry**
  - Add, edit, and remove food items persisted locally via **SQLite (`sqflite`)** with schema migration support.
  - Visual shelf-life progress bars with smooth color interpolation (`green → yellow → orange → red`) based on remaining days, plus a dynamic stamp overlay for expired items.
  - Custom product photos captured with the device camera (with automatic fallback to built-in `.webp` category illustrations and dynamic autocomplete suggestions).
  - Instant filtering (*All*, *Fresh*, *Expired*) and 6-way sorting (expiration urgency, date added, alphabetical).
- **On-Device Computer Vision Scanner *(In Active Development)***
  - Real-time live camera object detection powered by a custom **YOLO (`float32` TFLite)** model capable of recognizing **53 grocery categories** entirely on-device.
  - **Multi-item batch scanning workflow**: scan and confirm multiple groceries consecutively in one camera session, then review and assign expiration dates in a guided multi-draft wizard (`Product 1 of N`).
- **Pantry-Aware Recipe Discovery**
  - Cloud-hosted recipe database in **Firebase Cloud Firestore** featuring preparation time, nutritional density (`kcal / 100g`), step-by-step instructions, and source attribution.
  - **Two-tier ingredient matching**: automatically matches pantry items against recipe requirements via both **exact matches** (green pills) and **culinary alternatives/substitutes** (orange pills), with interactive modals displaying exact quantities and swap options.
  - Filter between *Matched to Pantry* and *All Recipes*, search by title, and sort by matched ingredient count.
- **Configurable Expiration Notifications**
  - Timezone-aware local notifications (`flutter_local_notifications`) scheduled natively on Android (`exactAllowWhileIdle`) and iOS.
  - User-configurable advance warning window (**1–14 days** before expiration) and preferred daily notification time, automatically rescheduling active reminders whenever settings or pantry items change.

---

## Architecture & Engineering Highlights

FoodSaver follows a clean **MVVM + Repository** architecture using `Provider` for dependency injection and reactive state management.

```mermaid
flowchart TD
    subgraph UI["Presentation Layer (Flutter Widgets)"]
        FS["FoodScreen"]
        LDS["FoodLiveDetectionScreen"]
        AES["AddEditFoodScreen"]
        RS["RecipesScreen & SelectedRecipeScreen"]
        SS["SettingsScreen"]
    end

    subgraph VM["ViewModel Layer (ChangeNotifier / Provider)"]
        FVM["FoodViewModel"]
        LDVM["LiveDetectionViewModel"]
        FASVM["FoodAddingSessionViewModel"]
        RVM["RecipesViewModel"]
        SVM["SettingsViewModel"]
    end

    subgraph DATA["Domain & Data Layer"]
        REPO["Repository (Single Source of Truth)"]
        SQL["DataBase (SQLite / sqflite)"]
        FIRE["Firebase Cloud Firestore"]
        NOTIF["NotificationService (Local Notifications)"]
        DET["DetectionService (Background Isolate + TFLite)"]
    end

    FS --> FVM
    LDS --> LDVM
    LDS --> FASVM
    AES --> FASVM
    AES --> FVM
    RS --> RVM
    SS --> SVM

    LDVM --> DET
    LDVM --> FASVM
    FVM --> REPO
    RVM --> REPO
    SVM --> REPO

    REPO --> SQL
    REPO --> FIRE
    REPO --> NOTIF
```



## Tech Stack

| Layer | Technologies & Packages |
| :--- | :--- |
| **Framework & Language** | Flutter (Material 3, Custom Theme, PL/EN Localization), Dart `^3.11.0` |
| **State Management & DI** | `provider` (`MultiProvider`, `ChangeNotifier`, `Selector`, `context.select`) |
| **Local Persistence** | `sqflite` (SQLite with versioned migrations), `path_provider` (local image storage) |
| **Cloud Backend** | `firebase_core`, `cloud_firestore` |
| **Computer Vision / ML** | `tflite_flutter` (LiteRT / YOLOv8-YOLO11 float32), `camera`, `image_picker`, Dart `Isolate` |
| **Notifications** | `flutter_local_notifications`, `timezone`, `flutter_timezone` |
| **UI & UX Utilities** | `flutter_typeahead`, `google_fonts` (Quicksand), `intl`, `url_launcher` |
| **Testing & Quality** | `flutter_test`, `mocktail`, `flutter_lints` |
| **Data Engineering (ETL)** | Python, `BeautifulSoup4`, `requests`, `google-genai` (Gemini API) |

---

## Project Structure

```text
lib/
├── main.dart                          # App entry point, Firebase/SQLite/Notifications init & MultiProvider setup
├── root_screen.dart                   # Bottom navigation shell with FadeIndexedStack
├── common/
│   ├── foodPresets.dart               # Category asset matching & preset definitions
│   ├── navigation.dart                # Custom slide/fade route transitions
│   ├── notification_service.dart      # Timezone-aware local push notification scheduler
│   └── widgets.dart                   # Reusable gradient containers, app bars & sort menu items
├── database/
│   ├── database.dart                  # SQLite singleton with schema creation & versioned migrations
│   ├── food_fields.dart               # SQLite table & column constants
│   ├── food_item.dart                 # Pantry item domain model & shelf-life calculations
│   ├── recipe.dart                    # Recipe & Ingredient models with direct/alternative match types
│   ├── repository.dart                # Single source of truth coordinating SQLite, Firestore & notifications
│   └── firebase/firebase_options.dart # Platform-specific Firebase configuration
├── food/
│   ├── main/                          # Pantry dashboard screen, FoodItemCard & FoodViewModel
│   ├── add&edit/                      # Multi-item draft wizard, FoodDraft model & FoodAddingSessionViewModel
│   └── live_detection/                # Real-time camera UI, CustomPainter overlay, Isolate TFLite DetectionService
├── recipes/                           # Recipe discovery screen, detail view, filters & RecipesViewModel
├── settings/                          # Notification lead-time & time-of-day settings screen & ViewModel
└── themes/                            # Centralized typography (Quicksand) & color palette configuration

assets/
├── drawable/                          # App launcher icons & WebP food category illustrations
├── fonts/Quicksand/                   # Bundled Quicksand font family weights
└── model/                             # On-device TFLite object detection model (best_float32.tflite) & labels.txt

docs/screenshots/                      # Application UI screenshots for documentation
web-scraping/                          # Python recipe scraper & Gemini LLM ingredient normalization scripts
test/                                  # Unit tests for models, repository, ViewModels & NotificationService
```

---

## Getting Started

### Prerequisites

- **Flutter SDK** compatible with Dart `^3.11.0`
- **Android Studio** / **Xcode** with an emulator or physical device (a physical device is recommended for testing live camera detection)
- Firebase project configuration (`firebase_options.dart` and Android `google-services.json` / iOS `GoogleService-Info.plist`)

### Installation & Run

1. **Clone the repository:**
   ```bash
   git clone https://github.com/Matthew-Calish/FoodSaver.git
   cd FoodSaver
   ```

2. **Install dependencies:**
   ```bash
   flutter pub get
   ```

3. **Run the application:**
   ```bash
   flutter run
   ```

### Testing

Run the unit test suite with:

```bash
flutter test
```

---

## Future Improvements

- **Smart Expiration Date Suggestions**: Automatically propose default shelf-life durations based on the recognized product category (e.g., dairy vs. dry goods) to make adding groceries nearly one-tap.
- **Expanded Computer Vision Capabilities**: Train on a broader dataset covering more grocery categories, experiment with `int8` / `float16` quantization and GPU/NNAPI/CoreML delegates for even faster inference, and add receipt/expiration-date OCR.
- **Larger Recipe Catalog**: Scrape, normalize, and index additional culinary sources in Cloud Firestore and prioritize recipes using ingredients closest to expiring.
- **Consumption & Zero-Waste Analytics**: Track user shopping habits, most frequently purchased categories, and saved-vs-expired food statistics over time.

---

## Contributors

| Contributor | Role & Responsibilities |
| :--- | :--- |
| **Patryk Kusper** | Model Training & Dataset Preparation |
| **Mateusz Kalisz** | Mobile Application Development (UI & Architecture) |
| **Kamil Chlebiej** | Recipe Web Scraping & Firebase Data Import |

