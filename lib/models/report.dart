import 'package:hive/hive.dart';

part 'report.g.dart';

@HiveType(typeId: 4)
class Report extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String reporterId;

  @HiveField(2)
  String reportedId;

  @HiveField(3)
  String type; // 'user', 'product', 'order', 'chat'

  @HiveField(4)
  String description;

  @HiveField(5)
  String status; // 'open', 'resolved', 'dismissed'

  @HiveField(6)
  DateTime createdAt;

  @HiveField(7)
  String? resolvedBy;

  Report({
    required this.id,
    required this.reporterId,
    required this.reportedId,
    required this.type,
    required this.description,
    required this.status,
    required this.createdAt,
    this.resolvedBy,
  });
}
