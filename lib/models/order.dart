import 'package:hive/hive.dart';

part 'order.g.dart';

@HiveType(typeId: 2)
class Order extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String buyerId;

  @HiveField(2)
  String sellerId;

  @HiveField(3)
  String productId;

  @HiveField(4)
  int quantity;

  @HiveField(5)
  double totalPrice;

  @HiveField(6)
  String status; // 'pending', 'processing', 'shipped', 'delivered', 'completed', 'cancelled'

  @HiveField(7)
  String paymentStatus; // 'pending', 'paid', 'released'

  @HiveField(8)
  DateTime createdAt;

  @HiveField(9)
  DateTime? completedAt;

  Order({
    required this.id,
    required this.buyerId,
    required this.sellerId,
    required this.productId,
    required this.quantity,
    required this.totalPrice,
    required this.status,
    required this.paymentStatus,
    required this.createdAt,
    this.completedAt,
  });
}
