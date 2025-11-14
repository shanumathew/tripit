import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';

part 'receipt.g.dart';

@HiveType(typeId: 2)
class Receipt extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String expenseId;

  @HiveField(2)
  late String imagePath;

  @HiveField(3)
  late DateTime uploadedAt;

  Receipt({String? id, required this.expenseId, required this.imagePath}) {
    this.id = id ?? const Uuid().v4();
    uploadedAt = DateTime.now();
  }
}
