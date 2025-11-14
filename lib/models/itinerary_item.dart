import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';

part 'itinerary_item.g.dart';

enum ItineraryCategory { travel, stay, food, activity, shopping }

@HiveType(typeId: 4)
class ItineraryItem extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String tripId;

  @HiveField(2)
  late String name;

  @HiveField(3)
  late DateTime dateTime;

  @HiveField(4)
  late String category;

  @HiveField(5)
  late String notes;

  @HiveField(6)
  late bool hasReminder;

  @HiveField(7)
  late String reminderType; // '1hour' or '1day'

  @HiveField(8)
  late DateTime createdAt;

  ItineraryItem({
    String? id,
    required this.tripId,
    required this.name,
    required this.dateTime,
    required this.category,
    this.notes = '',
    this.hasReminder = false,
    this.reminderType = '1hour',
  }) {
    this.id = id ?? const Uuid().v4();
    createdAt = DateTime.now();
  }
}
