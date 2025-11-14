import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';

part 'trip.g.dart';

@HiveType(typeId: 0)
class Trip extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String name;

  @HiveField(2)
  late DateTime startDate;

  @HiveField(3)
  late DateTime endDate;

  @HiveField(4)
  late DateTime createdAt;

  @HiveField(5)
  late double budget;

  @HiveField(6)
  late String destination;

  Trip({
    String? id,
    required this.name,
    required this.startDate,
    required this.endDate,
    this.budget = 0,
    this.destination = '',
  }) {
    this.id = id ?? const Uuid().v4();
    createdAt = DateTime.now();
  }

  int get durationDays => endDate.difference(startDate).inDays + 1;

  bool get isActive =>
      DateTime.now().isBefore(endDate) && DateTime.now().isAfter(startDate);

  bool get isUpcoming => DateTime.now().isBefore(startDate);
}
