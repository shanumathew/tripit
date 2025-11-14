import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';

part 'member.g.dart';

@HiveType(typeId: 1)
class Member extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String name;

  @HiveField(2)
  late String tripId;

  @HiveField(3)
  late DateTime createdAt;

  Member({String? id, required this.name, required this.tripId}) {
    this.id = id ?? const Uuid().v4();
    createdAt = DateTime.now();
  }
}
