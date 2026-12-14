# FoodFinder

**Discover and cook dishes from around the world: a Flutter app (Android + web) backed by the public TheMealDB API.**

[![Live demo](https://img.shields.io/badge/demo-foodfinder--plus.web.app-brightgreen)](https://foodfinder-plus.web.app/)
[![Google Play](https://img.shields.io/badge/Google%20Play-available-3DDC84?logo=googleplay&logoColor=white)](https://play.google.com/store/apps/details?id=com.mjd.foodfinder)
[![Flutter](https://img.shields.io/badge/Flutter-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![Last commit](https://img.shields.io/github/last-commit/Syf-Almjd/FoodFinder)](https://github.com/Syf-Almjd/FoodFinder/commits)
[![Stars](https://img.shields.io/github/stars/Syf-Almjd/FoodFinder?style=flat)](https://github.com/Syf-Almjd/FoodFinder/stargazers)

**Try it:** [web app](https://foodfinder-plus.web.app/) | [Google Play](https://play.google.com/store/apps/details?id=com.mjd.foodfinder)

## What it does

FoodFinder shows a feed of random dishes from TheMealDB, lets you search by dish name, and opens a details screen with ingredients, instructions and a link to a video tutorial. Dishes you like can be saved to a local favourites list.

## Features

- **Random dish feed** - ten distinct dishes per load, de-duplicated and topped up when the API returns repeats.
- **Debounced search** (400 ms) over HTTPS, with error handling and retry.
- **Dish details** - category and cuisine tags, ingredients, step-by-step instructions, YouTube link.
- **Favourites** stored on-device with `shared_preferences`.
- **Material 3 light and dark themes** (`adaptive_theme`).
- **Pork dishes are filtered out** of the feed.
- **Multi-platform:** Android build on Google Play and a web build hosted on Firebase Hosting.
- **Banner ads** via Google Mobile Ads on Android and iOS.
- **Tested:** widget tests for the home feed behaviour (single load, debounce, HTTPS, retry) and a light/dark render test of the home, favourites and details screens. The suite passed locally (`flutter test`, Flutter 3.38).

## Screenshots

| Home | Search | Dish details |
|---|---|---|
| <img src="assets/screenshots/6-home-light.jpeg" width="220"> | <img src="assets/screenshots/7-search-light.jpeg" width="220"> | <img src="assets/screenshots/8-details-light.jpeg" width="220"> |

| Home (dark) | Favourites (dark) |
|---|---|
| <img src="assets/screenshots/9-home-dark.jpeg" width="220"> | <img src="assets/screenshots/10-favourites-dark.jpeg" width="220"> |

## Tech stack

| Area | Technology |
|---|---|
| Framework | Flutter, Dart `>=3.1.2 <4.0.0` |
| State | `flutter_bloc` (Cubits for theme and local data) |
| Networking | `http` against TheMealDB (`www.themealdb.com/api/json/v1/1`) |
| Local storage | `shared_preferences` |
| UI | `adaptive_theme`, `introduction_screen`, `toastification`, Poppins font |
| Monetisation | `google_mobile_ads` |
| Hosting | Firebase Hosting (web target `foodfinder-plus`) |
| Testing / CI | `flutter_test`, `http` MockClient, GitHub Actions Android build check |

## Architecture

```mermaid
flowchart LR
    UI["Presentation<br/>HomePage, DetailsPage, FavouritesPage"] --> API["HttpRequestPage<br/>(data/Remote)"]
    API -->|"HTTPS GET random.php / search.php"| MDB[("TheMealDB API")]
    API --> M["FoodModel / Meal<br/>(domain/models)"]
    M --> UI
    UI <--> CUBIT["LocalDataCubit"]
    CUBIT <--> SP[("shared_preferences<br/>favourites")]
    THEME["ThemeBloc + AdaptiveTheme"] --> UI
```

```mermaid
sequenceDiagram
    actor U as User
    participant H as HomePage
    participant A as HttpRequestPage
    participant T as TheMealDB
    U->>H: types a query
    H->>H: debounce 400 ms
    H->>A: searchMeals(query)
    A->>T: GET search.php?s=query
    T-->>A: JSON meals
    A-->>H: List of Meal
    H-->>U: results (pork dishes hidden)
```

## Project structure

```text
FoodFinder/
├── lib/
│   ├── main.dart
│   └── src/
│       ├── app.dart                  # providers, theming, root widget
│       ├── config/                   # themes, colours, fonts, constants
│       ├── data/
│       │   ├── Remote/               # TheMealDB client with timeout and error type
│       │   └── local/                # LocalDataCubit (favourites)
│       ├── domain/                   # NavigationController, FoodModel
│       └── presentation/
│           ├── Modules/Home/         # feed, search, details
│           ├── Modules/Favourite/
│           └── Ads/
├── test/                             # behaviour + render tests
├── scripts/                          # adb-based CI helper scripts
├── .github/workflows/                # Android build check
├── firebase.json                     # web hosting config
└── pubspec.yaml
```

## Getting started

**Prerequisites:** Flutter SDK with Dart 3.1.2 or newer.

```bash
git clone https://github.com/Syf-Almjd/FoodFinder.git
cd FoodFinder
flutter pub get
flutter run            # pick a device, or add -d chrome for the web build
flutter test           # run the widget tests
```

Build and deploy the web app (requires your own Firebase project and the Firebase CLI):

```bash
flutter build web
firebase deploy --only hosting
```

No API key is needed: TheMealDB's public test endpoint is used. This repository contains no Firebase client config because the app uses Firebase only for web hosting; if you add Firebase services, supply your own project configuration.

## Status

Published personal project, live on Google Play and the web.

## Author

**Saif Almajd** - full-stack / Flutter engineer. GitHub: [@Syf-Almjd](https://github.com/Syf-Almjd)

Released under the [MIT License](LICENSE). Recipe data courtesy of [TheMealDB](https://www.themealdb.com/).
