import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';

part 'expense.g.dart';

enum SplitType { equal, exact, percentage }

enum ExpenseCategory {
  travel,
  accommodation,
  food,
  entertainment,
  shopping,
  other,
}

@HiveType(typeId: 5)
class Expense extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String tripId;

  @HiveField(2)
  late double amount;

  @HiveField(3)
  late String paidBy; // memberId

  @HiveField(4)
  late String splitType; // equal, exact, percentage

  @HiveField(5)
  late String description;

  @HiveField(6)
  late String category;

  @HiveField(7)
  late DateTime createdAt;

  @HiveField(8)
  late DateTime expenseDate;

  Expense({
    String? id,
    required this.tripId,
    required this.amount,
    required this.paidBy,
    required this.splitType,
    required this.description,
    required this.category,
    DateTime? expenseDate,
  }) {
    this.id = id ?? const Uuid().v4();
    createdAt = DateTime.now();
    this.expenseDate = expenseDate ?? DateTime.now();
  }
}
