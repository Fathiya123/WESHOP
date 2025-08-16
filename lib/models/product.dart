import 'package:hive/hive.dart';
part 'product.g.dart';

@HiveType(typeId: 1)
class Product extends HiveObject {
  @HiveField(0)
  String id;
  @HiveField(1)
  String sellerId;
  @HiveField(2)
  String name;
  @HiveField(3)
  String description;
  @HiveField(4)
  double price;
  @HiveField(5)
  int stock;
  @HiveField(6)
  List<String> images;
  @HiveField(7)
  String status;
  @HiveField(8)
  DateTime createdAt;

  Product({
    required this.id,
    required this.sellerId,
    required this.name,
    required this.description,
    required this.price,
    required this.stock,
    required this.images,
    required this.status,
    required this.createdAt,
  });

  Future<void> save() async {
    // Stub for Hive save
    // In real use: await this.save();
  }
}
