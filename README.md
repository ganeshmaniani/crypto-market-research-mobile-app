# Crypto Market Research App

A mini CoinGecko-style cryptocurrency market research application built with **Flutter**, **Riverpod 3**, **Dio**, **fl_chart**, **SharedPreferencesAsync**, and a lightweight **Node.js + Express** backend.

## Architecture & API Flow

The Flutter app follows a feature-based clean-layered architecture (`app/`, `core/`, `features/`) paired with **Riverpod 3** (`NotifierProvider` / `AsyncNotifierProvider`):

```text
Presentation (Pages / Widgets)
        │
        ▼
Presentation Providers (Riverpod Notifier / AsyncNotifier)
        │
        ▼
Domain Layer (UseCases + Abstract Repositories)
        │
        ▼
Data Layer (RepositoryImpl -> Remote/Local DataSource + Models)
        │
        ▼
Core Networking (ApiService -> DioClient + ApiInterceptor -> ApiConstants)
        │
        ▼
Node.js + Express Backend -> CoinGecko Public REST API
```

## Project Structure

```text
lib/
  main.dart
  app/
    app.dart
    constants/
      api_url.dart
      app_constants.dart
    theme/
      app_colors.dart
      app_theme.dart
  core/
    api/
      api_interceptor.dart
      api_response_helper.dart
      api_service.dart
      dio_client.dart
    di/
      injection.dart
    error/
      exceptions.dart
    storage/
      shared_pref_service.dart
    utils/
      formatters.dart
      json_helpers.dart
    widgets/
      coin_avatar.dart
  features/
    dashboard/
      presentation/pages/dashboard_page.dart
    markets/
      data/{datasources, models, repositories}
      domain/{repositories, usecases}
      presentation/{pages, providers, widgets}
    coin_details/
      data/{datasources, models, repositories}
      domain/{repositories, usecases}
      presentation/{pages, providers, widgets}
    market_stats/
      data/{datasources, models, repositories}
      domain/{repositories, usecases}
      presentation/{pages, providers, widgets}
    watchlist/
      data/{datasources, repositories}
      domain/{repositories, usecases}
      presentation/{pages, providers}
backend/
  app.js
  server.js
  package.json
  .env.example
```

## Running the Project

### 1. Start the Node.js Backend

```bash
cd backend
npm install
npm start
```

Optional environment variables (`backend/.env`, copied from `backend/.env.example`):

- `PORT=3000`
- `COINGECKO_BASE_URL=https://api.coingecko.com/api/v3`
- `COINGECKO_API_KEY=` (optional CoinGecko Demo API key)

### 2. Run the Flutter App

```bash
flutter pub get
flutter run
```

- Android emulator connects to `http://10.0.2.2:3000/api`.
- iOS simulator / desktop connects to `http://localhost:3000/api`.
- For a physical phone on the same Wi-Fi, pass your machine's LAN IP:

```bash
flutter run --dart-define=API_BASE_URL=http://<YOUR_PC_IP>:3000/api
```

## Verification Tests

```bash
flutter analyze
flutter test
npm --prefix backend test
```
# crypto-market-research-mobile-app
