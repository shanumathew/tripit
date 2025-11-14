import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';

part 'split_record.g.dart';

@HiveType(typeId: 3)
class SplitRecord extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String expenseId;

  @HiveField(2)
  late String memberId;

  @HiveField(3)
  late double amount;

  @HiveField(4)
  late DateTime createdAt;

  SplitRecord({
    String? id,
    required this.expenseId,
    required this.memberId,
    required this.amount,
  }) {
    this.id = id ?? const Uuid().v4();
    createdAt = DateTime.now();
  }
}
