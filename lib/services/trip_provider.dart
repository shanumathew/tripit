import 'package:flutter/foundation.dart';
import 'package:tripit/models/index.dart';
import 'package:tripit/database/hive_database.dart';

class TripProvider extends ChangeNotifier {
  Trip? _currentTrip;
  List<Trip> _trips = [];
  List<Member> _members = [];
  List<Expense> _expenses = [];
  List<ItineraryItem> _itineraryItems = [];
  List<SplitRecord> _splitRecords = [];

  Trip? get currentTrip => _currentTrip;
  List<Trip> get trips => _trips;
  List<Member> get members => _members;
  List<Expense> get expenses => _expenses;
  List<ItineraryItem> get itineraryItems => _itineraryItems;
  List<SplitRecord> get splitRecords => _splitRecords;

  Future<void> loadTrips() async {
    final box = HiveDatabase.getTripsBox();
    _trips = box.values.toList();
    notifyListeners();
  }

  Future<void> createTrip(Trip trip) async {
    final box = HiveDatabase.getTripsBox();
    await box.put(trip.id, trip);
    _trips.add(trip);
    notifyListeners();
  }

  Future<void> deleteTrip(String tripId) async {
    final box = HiveDatabase.getTripsBox();
    await box.delete(tripId);
    _trips.removeWhere((t) => t.id == tripId);
    if (_currentTrip?.id == tripId) {
      _currentTrip = null;
      _members.clear();
      _expenses.clear();
      _itineraryItems.clear();
    }
    notifyListeners();
  }

  Future<void> setCurrentTrip(String tripId) async {
    final box = HiveDatabase.getTripsBox();
    _currentTrip = box.get(tripId);

    // Load related data
    await loadMembers();
    await loadExpenses();
    await loadItineraryItems();
    await loadSplitRecords();

    notifyListeners();
  }

  Future<void> loadMembers() async {
    if (_currentTrip == null) return;
    final box = HiveDatabase.getMembersBox();
    _members = box.values.where((m) => m.tripId == _currentTrip!.id).toList();
    notifyListeners();
  }

  Future<void> addMember(Member member) async {
    final box = HiveDatabase.getMembersBox();
    await box.put(member.id, member);
    _members.add(member);
    notifyListeners();
  }

  Future<void> removeMember(String memberId) async {
    final box = HiveDatabase.getMembersBox();
    await box.delete(memberId);
    _members.removeWhere((m) => m.id == memberId);
    notifyListeners();
  }

  Future<void> loadExpenses() async {
    if (_currentTrip == null) return;
    final box = HiveDatabase.getExpensesBox();
    _expenses = box.values.where((e) => e.tripId == _currentTrip!.id).toList();
    _expenses.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    notifyListeners();
  }

  Future<void> addExpense(Expense expense) async {
    final box = HiveDatabase.getExpensesBox();
    await box.put(expense.id, expense);
    _expenses.add(expense);
    _expenses.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    notifyListeners();
  }

  Future<void> deleteExpense(String expenseId) async {
    final box = HiveDatabase.getExpensesBox();
    await box.delete(expenseId);
    _expenses.removeWhere((e) => e.id == expenseId);

    // Also delete associated split records
    final splitBox = HiveDatabase.getSplitRecordsBox();
    final splitsToDelete = _splitRecords
        .where((s) => s.expenseId == expenseId)
        .toList();
    for (var split in splitsToDelete) {
      await splitBox.delete(split.key);
      _splitRecords.removeWhere((s) => s.id == split.id);
    }

    notifyListeners();
  }

  Future<void> loadItineraryItems() async {
    if (_currentTrip == null) return;
    final box = HiveDatabase.getItineraryBox();
    _itineraryItems = box.values
        .where((i) => i.tripId == _currentTrip!.id)
        .toList();
    _itineraryItems.sort((a, b) => a.dateTime.compareTo(b.dateTime));
    notifyListeners();
  }

  Future<void> addItineraryItem(ItineraryItem item) async {
    final box = HiveDatabase.getItineraryBox();
    await box.put(item.id, item);
    _itineraryItems.add(item);
    _itineraryItems.sort((a, b) => a.dateTime.compareTo(b.dateTime));
    notifyListeners();
  }

  Future<void> deleteItineraryItem(String itemId) async {
    final box = HiveDatabase.getItineraryBox();
    await box.delete(itemId);
    _itineraryItems.removeWhere((i) => i.id == itemId);
    notifyListeners();
  }

  Future<void> loadSplitRecords() async {
    if (_currentTrip == null) return;
    final box = HiveDatabase.getSplitRecordsBox();
    _splitRecords = box.values.toList();
    notifyListeners();
  }

  Future<void> addSplitRecord(SplitRecord record) async {
    final box = HiveDatabase.getSplitRecordsBox();
    await box.put(record.id, record);
    _splitRecords.add(record);
    notifyListeners();
  }

  void clearCurrentTrip() {
    _currentTrip = null;
    _members.clear();
    _expenses.clear();
    _itineraryItems.clear();
    _splitRecords.clear();
    notifyListeners();
  }
}
