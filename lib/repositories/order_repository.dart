import 'package:hive/hive.dart';
import '../models/order.dart';
import '../services/hive_service.dart';
import 'product_repository.dart';

class OrderRepository {
  final Box<Order> _box = Hive.box<Order>(HiveService.ordersBox);
  final ProductRepository _productRepo = ProductRepository();

  List<Order> getAll() => _box.values.toList();

  Order? getById(String id) => _box.get(id);

  Future<void> add(Order order) async {
    await _box.put(order.id, order);
  }

  Future<void> update(Order order) async {
    await order.save();
  }

  Future<void> delete(String id) async {
    await _box.delete(id);
  }

  Future<bool> createOrder(Order order) async {
    // Reduce stock first
    final ok = await _productRepo.reduceStock(order.productId, order.quantity);
    if (!ok) return false;
    await add(order);
    return true;
  }

  Future<void> updateStatus(String orderId, String status) async {
    final o = getById(orderId);
    if (o == null) return;
    o.status = status;
    if (status == 'completed') {
      o.completedAt = DateTime.now();
    }
    await o.save();
  }
}
