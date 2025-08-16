import 'package:hive/hive.dart';
import '../models/product.dart';
import '../services/hive_service.dart';

class ProductRepository {
  final Box<Product> _box = Hive.box<Product>(HiveService.productsBox);

  List<Product> getAll() => _box.values.toList();

  Product? getById(String id) => _box.get(id);

  Future<void> add(Product product) async {
    await _box.put(product.id, product);
  }

  Future<void> update(Product product) async {
    await product.save();
  }

  Future<void> delete(String id) async {
    await _box.delete(id);
  }

  Future<bool> reduceStock(String productId, int quantity) async {
    final product = getById(productId);
    if (product == null) return false;
    if (product.stock < quantity) return false;
    product.stock = product.stock - quantity;
    await product.save();
    return true;
  }

  Future<void> increaseStock(String productId, int quantity) async {
    final product = getById(productId);
    if (product == null) return;
    product.stock = product.stock + quantity;
    await product.save();
  }
}
