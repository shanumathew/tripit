# TripIT - Travel Itinerary & Expense Splitting App

A beautiful, production-ready Flutter app for managing group travel itineraries and splitting expenses seamlessly among trip members.

## Features

✨ **Travel Planning**
- Create trips with start/end dates and budget tracking
- Add trip members for expense splitting
- Beautiful timeline view of all itinerary items
- Category-based organization (Travel, Stay, Food, Activity, Shopping)
- Optional reminders for important events

💰 **Smart Expense Splitting**
- Multiple split types: Equal, Exact Amount, or Percentage-based
- Automatic settlement calculation
- Real-time split summaries
- Category-wise spending breakdown with pie charts
- Budget progress tracking

📊 **Comprehensive Dashboard**
- Total trip cost overview with budget comparison
- Interactive pie charts for spending by category
- Settlement summary showing who owes whom
- Member balance tracking

🎨 **Beautiful UI**
- Clean, intuitive Material Design 3
- Color-coded categories
- Smooth transitions and animations
- Responsive layout for all screen sizes

## Project Structure

```
lib/
├── main.dart                 # App entry point
├── models/                   # Data models
│   ├── trip.dart
│   ├── member.dart
│   ├── expense.dart
│   ├── itinerary_item.dart
│   ├── split_record.dart
│   └── receipt.dart
├── screens/                  # UI Screens
│   ├── home_screen.dart
│   ├── create_trip_screen.dart
│   ├── trip_detail_screen.dart
│   ├── trip_dashboard_screen.dart
│   ├── itinerary_timeline_screen.dart
│   ├── expense_history_screen.dart
│   ├── add_expense_popup.dart
│   ├── add_itinerary_popup.dart
│   └── sample_data.dart
├── database/                 # Hive database setup
│   └── hive_database.dart
├── services/                 # Business logic
│   ├── trip_provider.dart    # State management
│   └── expense_splitting_service.dart
├── utils/                    # Utilities
│   ├── theme.dart            # App colors and spacing
│   ├── datetime_utils.dart
│   └── currency_utils.dart
└── widgets/                  # Reusable components
    └── common_widgets.dart

.github/workflows/
└── flutter_build.yml         # CI/CD Pipeline
```

## Getting Started

### Prerequisites
- Flutter 3.16.0 or higher
- Dart 3.0.0 or higher
- Android Studio / Xcode / VS Code

### Installation

1. **Clone the repository**
```bash
git clone <your-repo-url>
cd tripit
```

2. **Install dependencies**
```bash
flutter pub get
```

3. **Generate Hive adapters**
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

4. **Run the app**
```bash
flutter run
```

### First Time Setup
The app comes with sample data pre-loaded. You can:
- Explore the sample Paris trip
- View expense calculations and settlements
- Delete and create new trips
- Clear all data by uninstalling and reinstalling

## Usage Guide

### Creating a Trip
1. Tap the **+** FAB on home screen
2. Enter trip name, destination (optional), and budget (optional)
3. Add trip members (names only)
4. Tap "Create Trip"

### Adding Itinerary Items
1. In trip dashboard, tap the green calendar FAB
2. Enter event details:
   - Place/Event name
   - Date and time
   - Category (Travel/Stay/Food/Activity/Shopping)
   - Notes (optional)
   - Add reminder (1 hour or 1 day before)
3. Items automatically sort by date in timeline view

### Adding Expenses
1. In trip dashboard, tap the blue money FAB
2. Enter expense details:
   - Amount
   - Who paid (member name)
   - Category
   - Split type (Equal/Exact/Percentage)
   - Description
3. For non-equal splits:
   - **Exact**: Enter specific amounts for each person
   - **Percentage**: Enter percentage for each person
4. View automatic split summary
5. Settlement calculations update in real-time

### Dashboard Features
- **Total Cost Card**: Shows trip spending with budget progress bar
- **Category Breakdown**: Interactive pie chart of spending
- **Settlement Summary**: Who owes whom and how much

### Expense History
- Filter by category
- View split details for each expense
- Delete expenses (also removes associated splits)
- Expenses sorted by creation date

## Data Models

### Trip
```dart
- id: String (UUID)
- name: String
- startDate: DateTime
- endDate: DateTime
- destination: String
- budget: double
- createdAt: DateTime
```

### Member
```dart
- id: String (UUID)
- name: String
- tripId: String (Trip reference)
- createdAt: DateTime
```

### Expense
```dart
- id: String (UUID)
- tripId: String
- amount: double
- paidBy: String (Member ID)
- splitType: String (equal/exact/percentage)
- description: String
- category: String
- createdAt: DateTime
- expenseDate: DateTime
```

### ItineraryItem
```dart
- id: String (UUID)
- tripId: String
- name: String
- dateTime: DateTime
- category: String (travel/stay/food/activity/shopping)
- notes: String
- hasReminder: bool
- reminderType: String (1hour/1day)
- createdAt: DateTime
```

### SplitRecord
```dart
- id: String (UUID)
- expenseId: String
- memberId: String
- amount: double
- createdAt: DateTime
```

## Expense Splitting Algorithm

The app uses a greedy algorithm for optimal settlement calculation:

1. **Calculate Balances**: Each person's net balance (positive = owed, negative = owes)
2. **Identify Debtors & Creditors**: Separate who owes vs. who is owed
3. **Match Payments**: Greedily match debtors with creditors for minimum transactions
4. **Display Settlements**: Show final settlement list (A owes B $X)

**Example**:
- Alice paid $150 (hotel), owes Bob $50, Charlie $50
- Bob paid $90 (dinner), owes Alice $30, Charlie $30
- Charlie paid $200 (tickets), owes Alice $66.67, Bob $66.67

**Settlement**: Bob owes Alice $20, Charlie owes Bob $36.67, Alice owes Charlie $16.67

## State Management

Uses **Provider** for reactive state management:
- `TripProvider`: Manages all trip-related state
- Real-time updates across all screens
- Automatic persistence with Hive
- Efficient rebuilds with scoped listening

## Database

**Hive** (local NoSQL database):
- Type-safe with generated adapters
- Lightning-fast queries
- Works offline
- Minimal setup for production

**Boxes**:
- `trips`: All trips
- `members`: Trip members
- `expenses`: All expenses
- `itineraries`: Itinerary items
- `receipts`: Receipt images (reserved)
- `split_records`: Expense splits

## Styling & Theme

**Color Scheme**:
- Primary: `#6C5CE7` (Purple)
- Accent: `#00B894` (Green)
- Error: `#FF7675` (Red)
- Warning: `#FD79A8` (Pink)

**Category Colors**:
- Travel: `#74B9FF` (Blue)
- Accommodation: `#55EFC4` (Cyan)
- Food: `#FD79A8` (Pink)
- Entertainment: `#FFBE76` (Orange)
- Shopping: `#A29BFE` (Purple)

**Typography**: Material Design 3 with custom weights

## CI/CD Pipeline

### GitHub Actions Workflow
Triggers on push to `main` or `develop` branches:

1. **Build & Test**
   - Flutter setup
   - Dependency installation
   - Code generation
   - Static analysis
   - Code formatting check
   - Unit tests
   - Web build

2. **Deploy to Netlify** (only on main branch)
   - Builds optimized web version
   - Deploys to Netlify
   - Creates pull request comments

### Setup Instructions

1. **GitHub Secrets** (Settings → Secrets → Actions):
   ```
   NETLIFY_AUTH_TOKEN: <your-netlify-token>
   NETLIFY_SITE_ID: <your-netlify-site-id>
   ```

2. **Get Netlify Credentials**:
   - Visit [netlify.com](https://netlify.com)
   - Create new site or connect repository
   - Go to Site settings → API ID (NETLIFY_SITE_ID)
   - Create personal access token (NETLIFY_AUTH_TOKEN)

3. **Push to main**:
   ```bash
   git add .
   git commit -m "Deploy to production"
   git push origin main
   ```

## Building for Different Platforms

### Web (Recommended for Netlify)
```bash
flutter build web --release
```

### Android
```bash
flutter build apk --release
# or for app bundle:
flutter build appbundle --release
```

### iOS
```bash
flutter build ios --release
```

### Windows
```bash
flutter build windows --release
```

### macOS
```bash
flutter build macos --release
```

### Linux
```bash
flutter build linux --release
```

## Dependencies

```yaml
# UI & Navigation
flutter: sdk
provider: ^6.0.0
go_router: ^13.0.0

# Database
hive: ^2.2.3
hive_flutter: ^1.1.0
hive_generator: ^2.0.1

# Charts & Visualization
fl_chart: ^0.63.0

# Utilities
intl: ^0.19.0
uuid: ^4.0.0
cached_network_image: ^3.3.1
shimmer: ^3.0.0
lottie: ^2.6.0

# Development
build_runner: ^2.4.6
flutter_lints: ^6.0.0
```

## Development Tips

### Hot Reload
```bash
flutter run
# Press 'r' to hot reload
# Press 'R' to hot restart
```

### Code Generation
After modifying models:
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

### Format Code
```bash
dart format .
```

### Analyze
```bash
flutter analyze
```

### Run Tests
```bash
flutter test
```

## Production Checklist

- [ ] Update version in `pubspec.yaml`
- [ ] Update app name and description
- [ ] Add app icons (Android, iOS)
- [ ] Configure signing keys
- [ ] Test on real devices
- [ ] Run full test suite
- [ ] Generate release builds for all platforms
- [ ] Submit to app stores (Google Play, App Store)

## Customization Guide

### Change App Name
1. Update in `pubspec.yaml`
2. Android: `android/app/build.gradle`
3. iOS: `ios/Runner/Info.plist`

### Change Colors
Edit `lib/utils/theme.dart` and update `AppColors` class

### Add New Category
1. Add to model enums
2. Update `AppColors.categoryColors`
3. Add icon in `_getCategoryIcon()` methods

### Modify Split Types
1. Update `SplitType` enum in `expense.dart`
2. Update algorithm in `expense_splitting_service.dart`
3. Add UI in `add_expense_popup.dart`

## Troubleshooting

### Hive Adapter Error
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

### Database Issues
```bash
# Clear all Hive data:
HiveDatabase.clear()  // Call from code
# Or uninstall and reinstall app
```

### Build Errors
```bash
flutter clean
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
flutter run
```

### Web Deployment
Ensure `flutter_web_plugins` is properly configured in `web/plugins/generated_plugins.dart`

## Future Enhancements

- 📱 Push notifications for reminders
- 🏧 Receipt OCR for automatic expense extraction
- 🌐 Cloud sync and sharing
- 📧 Email settlement reports
- 💳 Payment integration
- 🗺️ Google Maps integration for itineraries
- 👥 Social sharing and collaboration
- 📈 Advanced analytics and reports

## License

This project is open source and available under the MIT License.

## Support

For issues, questions, or suggestions:
1. Open a GitHub issue
2. Create a detailed description with screenshots
3. Include device/platform information
4. Provide steps to reproduce

## Contributing

Contributions are welcome! Please:
1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Write/update tests
5. Submit a pull request

---

**Made with ❤️ for happy travels** 🌍✈️

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
