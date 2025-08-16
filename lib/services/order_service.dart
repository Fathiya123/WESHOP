import '../models/order.dart';
import '../repositories/order_repository.dart';
import 'account_service.dart';

class OrderService {
  final OrderRepository _repo = OrderRepository();
  final AccountService _account = AccountService();
  final double commissionPercent = 10.0; // example

  Future<bool> placeOrder(Order order) async {
    final ok = await _repo.createOrder(order);
    if (!ok) return false;

    // credit the admin temporarily (hold payment)
    await _account.credit(AccountService.adminKey, order.totalPrice);
    return true;
  }

  Future<void> completeOrder(String orderId) async {
    final o = _repo.getById(orderId);
    if (o == null) return;
    // distribute payment
    await _account.distributePayment(
      o.sellerId,
      o.totalPrice,
      commissionPercent,
    );
    await _repo.updateStatus(orderId, 'completed');
  }
}
