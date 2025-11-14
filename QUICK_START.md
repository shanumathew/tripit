# TripIT - Quick Start Guide

## What You Got ✨

A complete, production-ready Flutter app with:
- ✅ Travel itinerary planning with timeline view
- ✅ Smart group expense splitting (Equal/Exact/Percentage)
- ✅ Automatic settlement calculations
- ✅ Beautiful dashboard with charts
- ✅ Local offline database (Hive)
- ✅ State management (Provider)
- ✅ GitHub CI/CD workflows
- ✅ Netlify deployment ready
- ✅ Sample data included

## Quick Setup (5 minutes)

### Step 1: Install Dependencies
```bash
cd c:\Users\shanu.Nustartz\Desktop\TripIT\tripit
flutter pub get
```

### Step 2: Generate Hive Adapters
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

### Step 3: Run the App
```bash
flutter run -d chrome  # For web/desktop
# or
flutter run           # For connected device
```

**That's it!** The app opens with sample data pre-loaded.

## First Time in App

### What You'll See:
1. **Home Screen** - Paris trip example
2. **Dashboard Tab** - Total costs, charts, settlement summary
3. **Itinerary Tab** - Timeline of events
4. **Expenses Tab** - All expenses with splits

### Try These Actions:
1. **Create a new trip** - FAB in home screen
2. **Add event** - Green calendar FAB in trip detail
3. **Add expense** - Blue money FAB in trip detail
4. **View settlements** - Check dashboard settlement summary

## Key Features Explained

### 🎯 Creating a Trip
- Name, dates, destination (optional), budget (optional)
- Add members by name (names used throughout app)
- Minimum 1 member required

### 📅 Adding Itinerary Items
- Date + Time picker
- Categories: Travel, Stay, Food, Activity, Shopping
- Optional reminders (1 hour or 1 day before)
- View in beautiful timeline

### 💰 Adding Expenses
Three split methods:
- **Equal**: Everyone pays same amount
- **Exact**: Specify amount per person
- **Percentage**: Specify % per person

Auto-calculates who owes whom!

### 📊 Dashboard Shows:
- Total trip cost vs budget
- Pie chart by category
- Who owes whom (settlements)
- Real-time calculations

## File Organization

```
lib/
├── main.dart                    # Entry point
├── models/                      # Data models (Trip, Member, Expense, etc.)
├── screens/                     # All UI screens
├── services/                    # Business logic (splitting, state)
├── database/                    # Hive setup
├── utils/                       # Theme, date, currency helpers
└── widgets/                     # Reusable UI components
```

## Next Steps

### 1. Customize for Your Needs
- Change app name in `pubspec.yaml`
- Update colors in `lib/utils/theme.dart`
- Add/remove expense categories

### 2. Test on Devices
```bash
flutter run -d android    # Android phone
flutter run -d ios       # iPhone
flutter run -d chrome    # Web browser
```

### 3. Deploy to Netlify

**Setup (one-time)**:
1. Create [netlify.com](https://netlify.com) account
2. Go to Team Overview → Settings
3. Create personal access token (copy it)
4. Connect GitHub repository
5. Get your Site ID

**In your GitHub repo**:
Settings → Secrets and variables → Actions → New secret:
```
NETLIFY_AUTH_TOKEN: <paste-token>
NETLIFY_SITE_ID: <your-site-id>
```

**Deploy**:
```bash
git add .
git commit -m "Deploy to Netlify"
git push origin main    # Triggers auto-deployment
```

Your web app is live! 🚀

### 4. Build for App Stores
```bash
# Android
flutter build apk --release

# iOS  
flutter build ios --release

# Web (for Netlify)
flutter build web --release
```

## Common Tasks

### Clear All Data
```dart
// In a test screen or method:
await HiveDatabase.clear();
```

### Reload Sample Data
1. Uninstall app
2. Delete `.dart_tool` and `build/` folders
3. Run again

### Format Code
```bash
dart format .
```

### Run Tests
```bash
flutter test
```

### Fix Common Errors

**"Target of URI hasn't been generated"**
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

**"Hive box is not open"**
- Ensure `HiveDatabase.init()` is called in `main.dart`
- Don't open boxes before `Hive.initFlutter()`

**Build errors**
```bash
flutter clean
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
flutter run
```

## Understanding the Code

### State Management (Provider)
```dart
// Access trip data anywhere:
final tripProvider = context.read<TripProvider>();
tripProvider.currentTrip        // Current trip
tripProvider.members            // Trip members
tripProvider.expenses           // All expenses
tripProvider.itineraryItems     // All events
```

### Add Expense Example
```dart
final expense = Expense(
  tripId: tripId,
  amount: 100,
  paidBy: memberId,
  splitType: 'equal',  // or 'exact', 'percentage'
  description: 'Dinner',
  category: 'food',
);

await tripProvider.addExpense(expense);

// Then add splits
final split = SplitRecord(
  expenseId: expense.id,
  memberId: memberId,
  amount: 25,  // Equal share
);

await tripProvider.addSplitRecord(split);
```

### Calculate Settlements
```dart
final settlements = ExpenseSplittingService.calculateSettlements(
  expenses: tripProvider.expenses,
  members: tripProvider.members,
  splitRecords: tripProvider.splitRecords,
);

// settlements = [Settlement(fromMemberId, toMemberId, amount), ...]
```

## Customization Examples

### Add New Expense Category
1. Open `lib/models/expense.dart`
2. Update `ExpenseCategory` enum
3. Open `lib/utils/theme.dart`
4. Add color to `AppColors.categoryColors`
5. Update `_getCategoryIcon()` in screens

### Change Theme Colors
Edit `lib/utils/theme.dart`:
```dart
class AppColors {
  static const Color primary = Color(0xFF6C5CE7);  // Change this
  static const Color accent = Color(0xFF00B894);   // And this
  // ...
}
```

### Add New Feature
1. Update relevant model (if needed)
2. Add logic to service
3. Update UI in screen
4. Add to state management (TripProvider)

## Troubleshooting

### App won't start
```bash
flutter clean
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
flutter run
```

### Null pointer exceptions
- Check if `currentTrip` is null before using
- Use `tripProvider.loadTrips()` to load data

### UI not updating
- Wrap with `Consumer<TripProvider>`
- Call `notifyListeners()` in provider after changes

### Database issues
- Delete app and reinstall (clears Hive data)
- Clear with `HiveDatabase.clear()`

## Performance Tips

1. **Lazy load** - Don't load all data at once
2. **Use selectors** - `Consumer<TripProvider>(selector: ...)`
3. **Optimize charts** - Limit data points
4. **Cache images** - Use `cached_network_image`
5. **Test on devices** - Emulators can be slow

## Next Learning Topics

- 📚 [Flutter Docs](https://flutter.dev/docs)
- 🎨 [Material Design 3](https://m3.material.io)
- 📦 [Provider Docs](https://pub.dev/packages/provider)
- 💾 [Hive Guide](https://docs.hivedb.dev)
- 🚀 [Netlify Deploy](https://docs.netlify.com/cli/get-started)

## Support

Stuck? Check these:
1. **README.md** - Full documentation
2. **Code comments** - Each file has clear comments
3. **Sample data** - See how things work in `sample_data.dart`
4. **Error logs** - Flutter provides detailed error messages

## What's Next?

1. ✅ Run the app (flutter run)
2. ✅ Explore sample data
3. ✅ Create your own trip
4. ✅ Customize colors/categories
5. ✅ Deploy to Netlify
6. ✅ Share with your team!

---

**Happy travels and happy coding!** 🌍✨
