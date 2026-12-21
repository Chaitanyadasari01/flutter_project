# ExpenseEase — Personal Finance & Currency Web Dashboard

**College Internal Laboratory Examination Project**  
*Course Code:* **B23CS3112** — Tinkering Lab (User Interface Design Using Flutter)  
*Institution:* Sagi Ramakrishnam Raju Engineering College (Autonomous)  

---

## 1. Project Overview

**ExpenseEase** is a production-grade, responsive Flutter Web personal finance dashboard designed to meet all 5 core laboratory examination objectives:
1. **Multiple Screens & Navigation**: 6 interconnected screens with a desktop dark navy sidebar and responsive mobile bottom navigation.
2. **Provider State Management**: Dynamic calculations for income, expense, net balance, savings rate, and category breakdowns via `ChangeNotifier`.
3. **Public REST API Integration**: Live reference currency conversion via Frankfurter API (`https://api.frankfurter.dev/v2/rate/usd/inr`) with error, timeout, and loading states.
4. **Validated Forms**: Comprehensive form validation for transaction entry (positive amounts, required title/category, date selection, inline error rendering).
5. **Animations & Material 3 Theming**: Smooth entrance animations for KPI cards, animated chart interactions, and an app-wide Light / Dark theme toggle.

---

## 2. Architecture & Folder Structure

The project follows standard Flutter Clean Code conventions:

```text
flutter mini project/
├── pubspec.yaml                 # Dependencies: provider, http, fl_chart, intl, shared_preferences
├── web/
│   ├── index.html               # Responsive web container with modern loader
│   └── manifest.json            # PWA manifest
├── lib/
│   ├── main.dart                # MultiProvider & MaterialApp root
│   ├── models/
│   │   ├── transaction.dart     # ExpenseTransaction model, categories, icons, colors & JSON serialization
│   │   └── currency_rate.dart   # Frankfurter API response model & conversion math
│   ├── services/
│   │   ├── currency_service.dart# HTTP requests, timeout handling, and ECB reference rates
│   │   └── storage_service.dart # SharedPreferences browser storage + in-memory fallback
│   ├── providers/
│   │   ├── expense_provider.dart# ChangeNotifier for transactions, totals, filters, and persistence
│   │   └── theme_provider.dart  # ChangeNotifier for Light/Dark mode state
│   ├── theme/
│   │   └── app_theme.dart       # Material 3 design system, navy sidebar palette, and typography
│   ├── widgets/
│   │   ├── app_sidebar.dart     # Desktop navigation bar with active indicators and theme switcher
│   │   ├── app_bottom_nav.dart  # Mobile/tablet bottom navigation bar
│   │   ├── summary_card.dart    # KPI card with staggered entrance animation
│   │   ├── spending_pie_chart.dart # Interactive fl_chart pie chart
│   │   ├── transaction_tile.dart# Reusable transaction card with delete action
│   │   └── delete_confirmation_dialog.dart # Modal confirmation dialog
│   └── screens/
│       ├── main_shell.dart      # Responsive shell layout (Sidebar / BottomNav)
│       ├── dashboard_screen.dart# Balance, Income, Expenses, Pie Chart, and Recent Records
│       ├── transactions_screen.dart # Searchable & filterable history with deletion
│       ├── add_transaction_screen.dart  # Validated entry form with error states
│       ├── insights_screen.dart # Category analytics, share bars, and savings health
│       ├── currency_converter_screen.dart # Frankfurter REST API live exchange converter
│       └── settings_screen.dart # Theme toggle, currency preferences, reset demo data, exam info
├── test/
│   ├── expense_provider_test.dart # Unit tests for calculations, add/delete, and filters
│   └── currency_service_test.dart # Unit tests for JSON parsing and conversion math
└── README.md
```

---

## 3. Screen Breakdown

| Screen | Key Features |
|---|---|
| **1. Dashboard** | Animated KPI cards (Net Balance, Income, Expenses), `fl_chart` interactive spending breakdown, top recent transactions, quick-action shortcuts. |
| **2. Transactions** | Real-time text search, type filter chips (`All`, `Income`, `Expense`), delete confirmation modal, instant recalculation. |
| **3. Add Transaction** | Segmented type switcher, title validation, positive amount validator, category picker, date picker, SnackBar feedback. |
| **4. Insights** | Highest expense category highlight, savings rate health indicator, percentage share progress bars, visual pie chart. |
| **5. Currency Converter** | Live fetch from Frankfurter API (`https://api.frankfurter.dev/v2/rate/{base}/{quote}`), currency swapper, rate date indicator, loading/error states, and reference rate disclosure. |
| **6. Settings** | Light/Dark theme toggle, currency symbol selector (`₹`, `$`, `€`, `£`), "Reset Demo Data" confirmation dialog, and academic examination metadata. |

---

## 4. REST API Integration Details

- **Target Endpoint**: `https://api.frankfurter.dev/v2/rate/{base}/{quote}` (e.g. `https://api.frankfurter.dev/v2/rate/usd/inr`)
- **No API Keys or `.env` Required**: Uses the open European Central Bank (ECB) reference data published via Frankfurter.
- **Error & Resilience Handling**:
  - `TimeoutException`: 10-second timeout guard with user-friendly retry message.
  - `SocketException` / Network offline: Clear message indicating connection trouble.
  - HTTP status codes (200 OK vs 404 / 500) validated.
- **Important Disclosure**: Rates are central bank reference indicators published daily, not real-time forex trading quotes.

---

## 5. State Management (Provider Pattern)

Instead of passing states down through deep widget trees (`prop drilling`) or relying on disjointed `setState` calls, **ExpenseEase** utilizes `MultiProvider`:
1. **`ExpenseProvider` (`ChangeNotifier`)**: Central single source of truth for transactions. When a transaction is added or deleted, it recalculates `totalIncome`, `totalExpenses`, `netBalance`, and `categoryTotals`, then calls `notifyListeners()`.
2. **`ThemeProvider` (`ChangeNotifier`)**: Manages `ThemeMode.light` and `ThemeMode.dark`, notifying `MaterialApp` to re-theme the entire widget tree instantly.
3. **Consumer & Provider.of**: Screens listen to data changes reactively. For example, adding an expense on Screen 3 immediately updates the KPI cards on Screen 1 and the breakdown on Screen 4 without page reloads.

---

## 6. How to Run & Verify

### Prerequisites
Ensure Flutter SDK is installed and added to your system `PATH`.

### Terminal Commands:
```bash
# 1. Install dependencies
flutter pub get

# 2. Format source code according to Dart guidelines
dart format lib test

# 3. Analyze codebase for lints or issues
flutter analyze

# 4. Run automated unit tests
flutter test

# 5. Run the web application in Google Chrome
flutter run -d chrome

# 6. Build production release for Web
flutter build web
```

---

## 7. Viva Voce Q&A Cheat Sheet (For Internal Examination)

### Q1: Why use Provider instead of `setState`?
> **Answer**: `setState` only updates the local widget where it is called, causing tight coupling and difficulty sharing data across multiple screens. `Provider` implements the InheritedWidget and Observer pattern (`ChangeNotifier`). It centralizes state in `ExpenseProvider`, so when a transaction is added or deleted on one screen, all dependent screens (Dashboard, Transactions, Insights) update automatically via unidirectional data flow.

### Q2: How does the REST API call work in Flutter?
> **Answer**: We use the `http` package. We issue an asynchronous HTTP GET request using `await http.get(uri)`. The response is decoded using `json.decode(response.body)` into a typed model `CurrencyRate.fromJson()`. We handle asynchronous states with `_isLoading`, network timeouts via `.timeout(Duration(seconds: 10))`, and catch `SocketException` to display user-friendly error banners and retry buttons.

### Q3: How is form validation implemented?
> **Answer**: We wrap our input fields in a `Form` widget assigned a `GlobalKey<FormState>()`. Each `TextFormField` has a `validator` function returning `null` if valid or an error string if invalid. When the user taps Save, `_formKey.currentState!.validate()` executes all field validators simultaneously and displays clear red helper text under invalid inputs.

### Q4: How does responsive design work for Desktop and Mobile?
> **Answer**: We use `MediaQuery.of(context).size.width` and `LayoutBuilder`. When width is $\ge 850\text{px}$, the app renders a desktop dark navy sidebar (`AppSidebar`) with horizontal multi-column cards. When width is $< 850\text{px}$, it switches to a mobile `AppBar` and `BottomNavigationBar` (`AppBottomNav`) with vertically stacked cards.

### Q5: How do animations work in your app without performance drops?
> **Answer**: We use `AnimationController` with `SingleTickerProviderStateMixin` to drive `FadeTransition` and `SlideTransition` on the summary cards. Controllers are properly initialized in `initState()` and explicitly disposed in `dispose()` to prevent memory leaks.
