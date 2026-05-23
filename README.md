# Product Catalog Manager — Assignment 9
**Flutter | Provider State Management | HTTP API Integration | CRUD Operations**

---

## Quick Start

### 1. Get your crudcrud API key
1. Open https://crudcrud.com in your browser
2. Copy the unique URL shown — it looks like:
   ```
   https://crudcrud.com/api/abc123xyz456
   ```
3. Open `lib/core/constants/api_constants.dart`
4. Replace `YOUR_UNIQUE_ID` with your token:
   ```dart
   static const String baseUrl = 
      'https://crudcrud.com/api/8f4d2e7c1234567890abcdef';
   ```

### 2. Install dependencies
```bash
flutter pub get
```

### 3. Run the app
```bash
flutter run
```

---

## Project Structure

```
lib/
├── main.dart                          # Entry point + MultiProvider setup
│
├── core/
│   ├── constants/
│   │   └── api_constants.dart         # ← EDIT THIS: paste your crudcrud URL here
│   └── theme/
│       └── app_theme.dart             # Colors, text styles, button themes
│
├── models/
│   └── product.dart                   # Product data class + JSON serialisation
│
├── services/
│   └── product_service.dart           # HTTP GET / POST / PUT / DELETE
│
├── providers/
│   └── product_provider.dart          # ChangeNotifier — state + calls service
│
└── views/
    ├── home/
    │   ├── home_screen.dart           # Loading / empty / error / list states
    │   └── widgets/
    │       ├── product_card.dart      # Single product card (edit + delete)
    │       ├── loading_state.dart     # Animated shimmer skeleton
    │       └── empty_state.dart      # Illustrated empty-state with Add CTA
    └── product_form/
        └── product_form_screen.dart  # Add & Edit form (shared screen)
```

---

## Architecture Overview

```
UI (Views)  ──read/watch──▶  Provider  ──calls──▶  Service  ──HTTP──▶  crudcrud API
                ◀──notifyListeners──              ◀──returns objects──
```

| Layer | Responsibility |
|-------|---------------|
| **models/** | Pure Dart — no Flutter imports. JSON serialisation only. |
| **services/** | Network only — no state, no UI, no BuildContext. |
| **providers/** | State + business logic. Calls service, notifies listeners. |
| **views/** | UI only. Reads from provider, delegates actions to provider. |

---

## Provider API Usage Guide

| API | When to use | Example |
|-----|------------|---------|
| `context.read<T>()` | Calling a method (one-time) | `context.read<ProductProvider>().fetchProducts()` |
| `context.watch<T>()` | Reading state inside `build()` | `final p = context.watch<ProductProvider>();` |
| `Consumer<T>` | Sub-tree rebuild without rebuilding parent | `Consumer<ProductProvider>(builder: (ctx, p, _) {...})` |
| `Selector<T, S>` | Only one field — avoids rebuilds for other fields | `Selector<ProductProvider, bool>(selector: (_, p) => p.isLoading, ...)` |

---

## API Endpoints (crudcrud)

| Method | URL | Purpose | Success Code |
|--------|-----|---------|-------------|
| GET | `/products` | Fetch all products | 200 |
| POST | `/products` | Create product | 201 (returns new object with `_id`) |
| PUT | `/products/:id` | Update product | 200 (empty body) |
| DELETE | `/products/:id` | Delete product | 200 |

### Product JSON Shape
```json
{
  "_id": "64f3a1b2c7e8d9001a2b3c4d",
  "name": "Architect Chronograph",
  "price": 349.00
}
```
> ⚠️ `toJson()` intentionally omits `_id` — crudcrud assigns it automatically on POST.

---

## Important Notes

- **Free tier**: 100 requests per 24-hour window — use wisely during testing
- **Daily reset**: Your endpoint URL and data reset every 24 hours
- **New endpoint**: When it resets, update `api_constants.dart` with the new URL
- **`_id` field**: Always a `String`, never an `int`

---

## Common Mistakes (from assignment)

| ❌ Wrong | ✅ Correct |
|---------|----------|
| `context.watch()` in `initState` | `context.read()` in `initState` |
| Forgetting `notifyListeners()` | Call it after every state mutation |
| Including `_id` in POST body | `toJson()` returns only `name` and `price` |
| Hardcoding URL in widget | Use `ApiConstants.productsEndpoint` |
| No `if (mounted)` after `await` | Always check `mounted` before using context |

---

## Dependencies

```yaml
provider: ^6.1.2   # State management (ChangeNotifier + Consumer)
http: ^1.2.1       # HTTP requests (GET, POST, PUT, DELETE)
```
