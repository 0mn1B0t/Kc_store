# KCStore Manager — Flutter Desktop App

A complete phone & accessories store management app built with Flutter,
clean architecture, Bloc/Cubits, AutoRoute, and SQLite.

---

## Getting Started

### 1. Install dependencies

```bash
flutter pub get
```

### 2. Add Inter font files

Download Inter from https://fonts.google.com/specimen/Inter and place the
`.ttf` files in `assets/fonts/`:

```
assets/fonts/Inter-Regular.ttf
assets/fonts/Inter-Medium.ttf
assets/fonts/Inter-SemiBold.ttf
assets/fonts/Inter-Bold.ttf
```

Create the `assets/images/` folder (even if empty — it's declared in pubspec):

```bash
mkdir -p assets/fonts assets/images
```

### 3. Generate code (REQUIRED before first run)

This project uses `auto_route` for navigation and `injectable` for dependency
injection — both require code generation.

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

This generates:
- `lib/presentation/router/app_router.gr.dart`  (AutoRoute)
- `lib/core/di/injection.config.dart`           (Injectable)

> Re-run this command any time you add new routes or annotated classes.

### 4. Run the app

```bash
# Desktop (Windows / macOS / Linux)
flutter run -d windows
flutter run -d macos
flutter run -d linux

# Or pick a target interactively
flutter run
```

---

## Architecture

```
lib/
├── core/
│   ├── constants/     # AppConstants (currency, categories, prefs keys)
│   ├── database/      # DatabaseHelper (SQLite singleton)
│   ├── di/            # injection.dart + generated injection.config.dart
│   └── theme/         # AppTheme, AppColors, AppTextStyles
│
├── domain/            # Pure Dart — no Flutter imports
│   ├── entities/      # Product, Sale, SaleItem
│   ├── failures/      # Typed failures (DatabaseFailure, etc.)
│   ├── repositories/  # Abstract contracts
│   └── usecases/      # Single-responsibility use cases
│
├── data/
│   ├── models/        # ProductModel, SaleModel (fromMap / toMap)
│   └── repositories/  # SQLite implementations
│
└── presentation/
    ├── router/        # AppRouter (AutoRoute)
    ├── screens/
    │   ├── dashboard/
    │   ├── inventory/
    │   ├── sales/
    │   ├── history/
    │   ├── reports/
    │   ├── settings/
    │   └── shell/
    └── widgets/       # Shared: AppCard, EmptyState, StatusBadge, SkeletonBox
```

---

## DI Annotations Quick Reference

| Annotation               | Scope       | Used on                        |
|--------------------------|-------------|--------------------------------|
| `@singleton`             | App-wide    | `DatabaseHelper`               |
| `@LazySingleton(as: T)`  | App-wide    | Repository implementations     |
| `@lazySingleton`         | App-wide    | All use cases                  |
| `@injectable`            | Factory     | All Cubits (new per screen)    |

---

## Screens

| Screen           | Route             | Description                                  |
|------------------|-------------------|----------------------------------------------|
| Dashboard        | `/dashboard`      | KPI cards, low stock alerts, quick actions   |
| Inventory        | `/inventory`      | Product list, search, filter, CRUD           |
| Add/Edit Product | `/inventory/add`  | Form with barcode scanner                    |
| New Sale         | `/new-sale`       | Product grid, cart, customer details         |
| Receipt          | `/receipt/:id`    | On-screen preview, PDF export, print         |
| Sales History    | `/history`        | Transaction list, date filters, search       |
| Sale Detail      | `/history/:id`    | Full breakdown, reprint button               |
| Reports          | `/reports`        | Revenue chart, top products, profit summary  |
| Settings         | `/settings`       | Store info, low stock threshold              |