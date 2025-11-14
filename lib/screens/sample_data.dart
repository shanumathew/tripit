import 'package:tripit/models/index.dart';
import 'package:tripit/database/hive_database.dart';

Future<void> loadSampleData() async {
  final tripsBox = HiveDatabase.getTripsBox();
  final membersBox = HiveDatabase.getMembersBox();
  final expensesBox = HiveDatabase.getExpensesBox();
  final itineraryBox = HiveDatabase.getItineraryBox();
  final splitBox = HiveDatabase.getSplitRecordsBox();

  // Create sample trip
  final trip = Trip(
    name: 'Paris Adventure 2024',
    startDate: DateTime.now().add(const Duration(days: 5)),
    endDate: DateTime.now().add(const Duration(days: 12)),
    destination: 'Paris, France',
    budget: 2000,
  );

  await tripsBox.put(trip.id, trip);

  // Add members
  final alice = Member(name: 'Alice', tripId: trip.id);
  final bob = Member(name: 'Bob', tripId: trip.id);
  final charlie = Member(name: 'Charlie', tripId: trip.id);

  await membersBox.put(alice.id, alice);
  await membersBox.put(bob.id, bob);
  await membersBox.put(charlie.id, charlie);

  // Add itinerary items
  final itinerary1 = ItineraryItem(
    tripId: trip.id,
    name: 'Arrive at Paris CDG',
    dateTime: trip.startDate.add(const Duration(hours: 10)),
    category: 'travel',
    notes: 'Flight arrives at 10:00 AM',
    hasReminder: true,
    reminderType: '1day',
  );

  final itinerary2 = ItineraryItem(
    tripId: trip.id,
    name: 'Check in Hotel',
    dateTime: trip.startDate.add(const Duration(hours: 12)),
    category: 'stay',
    notes: 'Hotel Le Marais',
  );

  final itinerary3 = ItineraryItem(
    tripId: trip.id,
    name: 'Eiffel Tower Visit',
    dateTime: trip.startDate.add(const Duration(days: 1, hours: 14)),
    category: 'activity',
    notes: 'Book tickets online',
  );

  final itinerary4 = ItineraryItem(
    tripId: trip.id,
    name: 'Dinner at Bistro',
    dateTime: trip.startDate.add(const Duration(days: 1, hours: 19)),
    category: 'food',
  );

  await itineraryBox.put(itinerary1.id, itinerary1);
  await itineraryBox.put(itinerary2.id, itinerary2);
  await itineraryBox.put(itinerary3.id, itinerary3);
  await itineraryBox.put(itinerary4.id, itinerary4);

  // Add sample expenses
  final expense1 = Expense(
    tripId: trip.id,
    amount: 150,
    paidBy: alice.id,
    splitType: 'equal',
    description: 'Hotel first night',
    category: 'accommodation',
  );

  final expense2 = Expense(
    tripId: trip.id,
    amount: 90,
    paidBy: bob.id,
    splitType: 'equal',
    description: 'Dinner at Bistro',
    category: 'food',
  );

  final expense3 = Expense(
    tripId: trip.id,
    amount: 200,
    paidBy: charlie.id,
    splitType: 'equal',
    description: 'Eiffel Tower tickets',
    category: 'activity',
  );

  await expensesBox.put(expense1.id, expense1);
  await expensesBox.put(expense2.id, expense2);
  await expensesBox.put(expense3.id, expense3);

  // Add splits for expense 1 (Hotel - equal split)
  final split1_1 = SplitRecord(
    expenseId: expense1.id,
    memberId: alice.id,
    amount: 50,
  );
  final split1_2 = SplitRecord(
    expenseId: expense1.id,
    memberId: bob.id,
    amount: 50,
  );
  final split1_3 = SplitRecord(
    expenseId: expense1.id,
    memberId: charlie.id,
    amount: 50,
  );

  await splitBox.put(split1_1.id, split1_1);
  await splitBox.put(split1_2.id, split1_2);
  await splitBox.put(split1_3.id, split1_3);

  // Add splits for expense 2 (Dinner - equal split)
  final split2_1 = SplitRecord(
    expenseId: expense2.id,
    memberId: alice.id,
    amount: 30,
  );
  final split2_2 = SplitRecord(
    expenseId: expense2.id,
    memberId: bob.id,
    amount: 30,
  );
  final split2_3 = SplitRecord(
    expenseId: expense2.id,
    memberId: charlie.id,
    amount: 30,
  );

  await splitBox.put(split2_1.id, split2_1);
  await splitBox.put(split2_2.id, split2_2);
  await splitBox.put(split2_3.id, split2_3);

  // Add splits for expense 3 (Tickets - equal split)
  final split3_1 = SplitRecord(
    expenseId: expense3.id,
    memberId: alice.id,
    amount: 200 / 3,
  );
  final split3_2 = SplitRecord(
    expenseId: expense3.id,
    memberId: bob.id,
    amount: 200 / 3,
  );
  final split3_3 = SplitRecord(
    expenseId: expense3.id,
    memberId: charlie.id,
    amount: 200 / 3,
  );

  await splitBox.put(split3_1.id, split3_1);
  await splitBox.put(split3_2.id, split3_2);
  await splitBox.put(split3_3.id, split3_3);
}
