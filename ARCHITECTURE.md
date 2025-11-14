# TripIT - Architecture & Technical Overview

## System Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                        TripIT Application                        │
├─────────────────────────────────────────────────────────────────┤
│                                                                   │
│  ┌─────────────────────────────────────────────────────────┐   │
│  │                    UI Layer (Screens)                   │   │
│  ├─────────────────────────────────────────────────────────┤   │
│  │  HomeScreen │ CreateTripScreen │ TripDetailScreen       │   │
│  │  DashboardScreen │ TimelineScreen │ HistoryScreen       │   │
│  │  AddExpensePopup │ AddItineraryPopup │ SplitSummary     │   │
│  └─────────────────────────────────────────────────────────┘   │
│                           ↓                                      │
│  ┌─────────────────────────────────────────────────────────┐   │
│  │              State Management (Provider)                │   │
│  ├─────────────────────────────────────────────────────────┤   │
│  │  TripProvider (ChangeNotifier)                          │   │
│  │  - currentTrip                                          │   │
│  │  - trips, members, expenses, itinerary                 │   │
│  │  - splitRecords                                         │   │
│  └─────────────────────────────────────────────────────────┘   │
│                           ↓                                      │
│  ┌─────────────────────────────────────────────────────────┐   │
│  │              Services (Business Logic)                  │   │
│  ├─────────────────────────────────────────────────────────┤   │
│  │  ExpenseSplittingService                                │   │
│  │  - calculateSettlements()                               │   │
│  │  - getMemberBalances()                                  │   │
│  │  - getExpenseByCategory()                               │   │
│  └─────────────────────────────────────────────────────────┘   │
│                           ↓                                      │
│  ┌─────────────────────────────────────────────────────────┐   │
│  │              Database Layer (Hive)                      │   │
│  ├─────────────────────────────────────────────────────────┤   │
│  │  Boxes:                                                 │   │
│  │  - trips (Trip objects)                                 │   │
│  │  - members (Member objects)                             │   │
│  │  - expenses (Expense objects)                           │   │
│  │  - itineraries (ItineraryItem objects)                 │   │
│  │  - split_records (SplitRecord objects)                 │   │
│  │  - receipts (Receipt objects)                           │   │
│  └─────────────────────────────────────────────────────────┘   │
│                           ↓                                      │
│  ┌─────────────────────────────────────────────────────────┐   │
│  │              Persistence Layer                          │   │
│  ├─────────────────────────────────────────────────────────┤   │
│  │  Device Local Storage (Offline-First)                   │   │
│  │  No network calls, no server dependency                 │   │
│  └─────────────────────────────────────────────────────────┘   │
│                                                                   │
└─────────────────────────────────────────────────────────────────┘
```

## Data Model Relationships

```
                    ┌─────────────────────────────┐
                    │         Trip (1)             │
                    │  - id, name, dates, budget  │
                    └──────────┬────────────────────┘
                               │ (1:N)
                    ┌──────────┴────────────────┐
                    │                           │
        ┌───────────▼──────────┐   ┌───────────▼──────────┐
        │   Members (Many)     │   │ Expenses (Many)      │
        │  - id, name, tripId  │   │  - id, amount, paid  │
        └──────────────────────┘   │  - splitType, desc   │
                                   └───────────┬──────────┘
                                               │ (1:N)
                                    ┌──────────▼──────────┐
                                    │ SplitRecords (Many) │
                                    │  - memberId, amount │
                                    └────────────────────┘

        ┌──────────────────────┐   ┌───────────────────────┐
        │ ItineraryItems (Many)│   │ Receipts (Many)       │
        │  - id, name, date    │   │  - id, imagePath      │
        │  - category, notes   │   │  - expenseId, uploadAt│
        └──────────────────────┘   └───────────────────────┘
```

## Data Flow Diagram

```
User Input (UI)
    ↓
Form Validation
    ↓
Create Model Object
    ↓
Provider Method Called
    ↓
Save to Hive Database
    ↓
Load Related Data
    ↓
Calculate Business Logic
    ↓
Update Provider State
    ↓
notify_listeners()
    ↓
Consumer Widgets Rebuild
    ↓
UI Updates
```

## Expense Splitting Algorithm Flow

```
┌─────────────────────────────────────────────────────┐
│ Start: User adds expense with split configuration   │
└──────────────────┬──────────────────────────────────┘
                   ↓
           ┌───────────────────┐
           │ Get All Expenses  │
           │ Get All Members   │
           │ Get All Splits    │
           └───────────┬───────┘
                       ↓
           ┌───────────────────────────┐
           │ For each member:          │
           │ Calculate net balance     │
           │ (money owed - money paid) │
           └───────────┬───────────────┘
                       ↓
           ┌───────────────────────────┐
           │ Identify:                 │
           │ - Debtors (owes money)    │
           │ - Creditors (owed money)  │
           └───────────┬───────────────┘
                       ↓
           ┌───────────────────────────┐
           │ Greedy Matching:          │
           │ For each debtor:          │
           │   For each creditor:      │
           │     Create settlement     │
           └───────────┬───────────────┘
                       ↓
           ┌───────────────────────────┐
           │ Return Settlements List   │
           └───────────┬───────────────┘
                       ↓
           ┌───────────────────────────┐
           │ Display to User:          │
           │ "A owes B: $50"          │
           │ "C owes B: $25"          │
           └───────────────────────────┘
```

## File Organization

```
lib/
│
├── main.dart
│   └─ App initialization, theme, routes
│
├── models/                    [DATA LAYER]
│   ├── trip.dart             - Trip entity
│   ├── member.dart           - Group member
│   ├── expense.dart          - Expense record
│   ├── itinerary_item.dart   - Event/activity
│   ├── split_record.dart     - Expense split
│   ├── receipt.dart          - Receipt image
│   └── index.dart            - Model exports
│
├── database/                  [PERSISTENCE]
│   └── hive_database.dart    - Hive setup & management
│
├── services/                  [BUSINESS LOGIC]
│   ├── trip_provider.dart    - State management
│   └── expense_splitting_service.dart - Algorithms
│
├── screens/                   [PRESENTATION]
│   ├── home_screen.dart
│   ├── create_trip_screen.dart
│   ├── trip_detail_screen.dart
│   ├── trip_dashboard_screen.dart
│   ├── itinerary_timeline_screen.dart
│   ├── expense_history_screen.dart
│   ├── add_expense_popup.dart
│   ├── add_itinerary_popup.dart
│   └── sample_data.dart
│
├── utils/                     [HELPERS]
│   ├── theme.dart            - Colors & spacing
│   ├── datetime_utils.dart   - Date formatting
│   ├── currency_utils.dart   - Money formatting
│   └── index.dart            - Utils exports
│
└── widgets/                   [UI COMPONENTS]
    └── common_widgets.dart   - Reusable widgets
```

## State Management Flow

```
┌──────────────────────────────────────────────────┐
│           TripProvider (ChangeNotifier)           │
├──────────────────────────────────────────────────┤
│                                                   │
│  State:                                           │
│  ├── Trip? _currentTrip                          │
│  ├── List<Trip> _trips                           │
│  ├── List<Member> _members                       │
│  ├── List<Expense> _expenses                     │
│  ├── List<ItineraryItem> _itineraryItems        │
│  └── List<SplitRecord> _splitRecords            │
│                                                   │
│  Methods:                                        │
│  ├── loadTrips()                                │
│  ├── createTrip()         → notifyListeners()   │
│  ├── setCurrentTrip()     → loads related data  │
│  ├── addExpense()         → notifyListeners()   │
│  ├── addMember()          → notifyListeners()   │
│  ├── deleteExpense()      → notifyListeners()   │
│  └── ... (18 methods total)                     │
│                                                   │
└──────────────────────────────────────────────────┘
         ↓ notifyListeners()
┌──────────────────────────────────────────────────┐
│          UI Layer (Consumer Widgets)              │
├──────────────────────────────────────────────────┤
│  Consumer<TripProvider>(                         │
│    builder: (context, provider, _) {            │
│      // Rebuilds when notifyListeners() called  │
│      return MyWidget();                          │
│    }                                             │
│  )                                               │
└──────────────────────────────────────────────────┘
```

## Request Flow Example

**Scenario: User adds an expense of $100 split equally among 3 members**

```
1. UI: AddExpensePopup shows form
   ↓
2. User enters:
   - Amount: $100
   - Paidby: Alice
   - SplitType: equal
   - Description: Dinner
   ↓
3. User taps "Add" button
   ↓
4. Validation check
   ✓ Amount > 0
   ✓ Paidby selected
   ✓ Description not empty
   ↓
5. Create Expense object
   Expense(
     tripId: trip1,
     amount: 100,
     paidBy: alice_id,
     splitType: 'equal',
     description: 'Dinner',
   )
   ↓
6. Call tripProvider.addExpense(expense)
   ↓
7. Save to Hive database
   ↓
8. Create SplitRecord for each member
   - Alice: $33.33
   - Bob: $33.33
   - Charlie: $33.33
   ↓
9. Calculate settlements
   - Before: Alice owes Bob, Charlie owes Alice...
   - After: Settlement transactions generated
   ↓
10. Call tripProvider.addSplitRecord() × 3
    ↓
11. Provider.notifyListeners()
    ↓
12. All Consumer widgets rebuild
    ↓
13. UI shows split summary popup
    ↓
14. Display: "Alice owes Bob $X", "Charlie owes..."
    ↓
15. User sees settlement summary
    ↓
16. Dashboard updates with new totals
    ↓
17. Done ✓
```

## Deployment Architecture

```
┌──────────────────────────┐
│   Local Development      │
│   flutter run            │
└──────────┬───────────────┘
           │
           │ git push
           ↓
┌──────────────────────────────────┐
│  GitHub Repository               │
│  tripit/                         │
│  ├── .github/workflows/          │
│  │   └── flutter_build.yml       │
│  ├── lib/                        │
│  ├── pubspec.yaml                │
│  └── netlify.toml                │
└──────────┬───────────────────────┘
           │ GitHub Actions Trigger
           ↓
┌──────────────────────────────────┐
│  GitHub Actions Runner           │
│  1. Checkout code                │
│  2. Install Flutter              │
│  3. Get dependencies             │
│  4. Generate code                │
│  5. Run tests                    │
│  6. Analyze code                 │
│  7. Build web (release)          │
└──────────┬───────────────────────┘
           │ If main branch
           ↓
┌──────────────────────────────────┐
│  Netlify                         │
│  1. Receive build artifacts      │
│  2. Deploy to CDN                │
│  3. Distribute globally          │
│  4. Create live URL              │
└──────────┬───────────────────────┘
           ↓
      https://your-site-id.netlify.app

Status Dashboard:
├── GitHub: Shows build status
├── Netlify: Shows deployment status
└── Both: Show logs for debugging
```

## Security Architecture

```
┌─────────────────────────────────────────┐
│          Application Layer              │
├─────────────────────────────────────────┤
│  ✓ No user authentication stored        │
│  ✓ No API keys in code                  │
│  ✓ Type-safe with Hive                  │
│  ✓ Input validation                     │
│  ✓ Error handling                       │
└────────────┬────────────────────────────┘
             ↓
┌─────────────────────────────────────────┐
│          Local Storage Layer            │
├─────────────────────────────────────────┤
│  ✓ Hive database (encrypted at rest)   │
│  ✓ Local device storage only            │
│  ✓ No cloud sync (optional)             │
│  ✓ No data telemetry                    │
└────────────┬────────────────────────────┘
             ↓
┌─────────────────────────────────────────┐
│          Device OS Layer                │
├─────────────────────────────────────────┤
│  ✓ Platform-specific encryption         │
│  ✓ App isolation                        │
│  ✓ Permission system                    │
│  ✓ Secure storage APIs                  │
└─────────────────────────────────────────┘
```

## Performance Optimization

```
Code Optimization:
├── Efficient Rebuilds
│   └─ Consumer<TripProvider>(selector: ...)
├── Lazy Loading
│   └─ Load data on-demand
└── Memoization
    └─ Cache expensive computations

Database Optimization:
├── Indexed Queries
│   └─ tripId index on boxes
├── Selective Loading
│   └─ Load only needed data
└── Bulk Operations
    └─ Batch writes when possible

UI Optimization:
├── Image Caching
│   └─ cached_network_image package
├── List Virtualization
│   └─ ListView renders visible items
└── Animations
    └─ 60 FPS hardware acceleration
```

## Testing Architecture

```
Test Pyramid:
        ▲
       ╱ ╲
      ╱E2E╲           (5-10%)
     ╱─────╲
    ╱       ╲
   ╱ Widget  ╲       (20-30%)
  ╱───────────╲
 ╱             ╲
╱   Unit Tests  ╲   (60-70%)
╱───────────────╲

Unit Tests:
├── ExpenseSplittingService
├── CurrencyUtils
└── DateTimeUtils

Widget Tests:
├── CommonWidgets
├── Screens
└── Popups

Integration Tests:
├── Full Trip Creation
├── Expense Flow
└── Settlement Calculation
```

---

## Next Steps

1. **Understand the Flow** - Follow data from UI to database
2. **Explore Models** - See how entities are structured
3. **Study Services** - Learn the business logic
4. **Review Screens** - Understand UI patterns
5. **Test Locally** - Run and verify behavior
6. **Deploy** - Follow CI/CD pipeline

---

**Ready to explore the code?** Start with `lib/main.dart` and follow the imports!

