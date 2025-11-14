import 'package:hive_flutter/hive_flutter.dart';
import '../models/index.dart';

class HiveDatabase {
  static const String tripBoxName = 'trips';
  static const String memberBoxName = 'members';
  static const String expenseBoxName = 'expenses';
  static const String itineraryBoxName = 'itineraries';
  static const String receiptsBoxName = 'receipts';
  static const String splitRecordsBoxName = 'split_records';

  static Future<void> init() async {
    await Hive.initFlutter();

    // Register adapters
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(TripAdapter());
    }
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(MemberAdapter());
    }
    if (!Hive.isAdapterRegistered(2)) {
      Hive.registerAdapter(ReceiptAdapter());
    }
    if (!Hive.isAdapterRegistered(3)) {
      Hive.registerAdapter(SplitRecordAdapter());
    }
    if (!Hive.isAdapterRegistered(4)) {
      Hive.registerAdapter(ItineraryItemAdapter());
    }
    if (!Hive.isAdapterRegistered(5)) {
      Hive.registerAdapter(ExpenseAdapter());
    }

    // Open boxes
    await Hive.openBox<Trip>(tripBoxName);
    await Hive.openBox<Member>(memberBoxName);
    await Hive.openBox<Expense>(expenseBoxName);
    await Hive.openBox<ItineraryItem>(itineraryBoxName);
    await Hive.openBox<Receipt>(receiptsBoxName);
    await Hive.openBox<SplitRecord>(splitRecordsBoxName);
  }

  static Box<Trip> getTripsBox() => Hive.box<Trip>(tripBoxName);
  static Box<Member> getMembersBox() => Hive.box<Member>(memberBoxName);
  static Box<Expense> getExpensesBox() => Hive.box<Expense>(expenseBoxName);
  static Box<ItineraryItem> getItineraryBox() =>
      Hive.box<ItineraryItem>(itineraryBoxName);
  static Box<Receipt> getReceiptsBox() => Hive.box<Receipt>(receiptsBoxName);
  static Box<SplitRecord> getSplitRecordsBox() =>
      Hive.box<SplitRecord>(splitRecordsBoxName);

  static Future<void> clear() async {
    await Hive.deleteBoxFromDisk(tripBoxName);
    await Hive.deleteBoxFromDisk(memberBoxName);
    await Hive.deleteBoxFromDisk(expenseBoxName);
    await Hive.deleteBoxFromDisk(itineraryBoxName);
    await Hive.deleteBoxFromDisk(receiptsBoxName);
    await Hive.deleteBoxFromDisk(splitRecordsBoxName);
  }
}
