import 'package:hive/hive.dart';

part 'user.g.dart';

@HiveType(typeId: 0)
class User extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  String email;

  @HiveField(3)
  String phone;

  @HiveField(4)
  String role; // 'admin', 'seller', 'buyer'

  @HiveField(5)
  String status; // 'active', 'blocked', 'pending'

  @HiveField(6)
  DateTime createdAt;

  @HiveField(7)
  String? approvedBy; // Admin ID (for sellers)

  @HiveField(8)
  double balance; // seller/admin balance

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
    required this.status,
    required this.createdAt,
    this.approvedBy,
    this.balance = 0.0,
  });
}
