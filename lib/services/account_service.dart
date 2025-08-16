import 'package:hive/hive.dart';
import 'hive_service.dart';

class AccountService {
  static const adminKey = 'admin';

  final Box<double> _balances = Hive.box<double>(HiveService.balancesBox);

  double getBalance(String key) => _balances.get(key, defaultValue: 0.0) ?? 0.0;

  Future<void> credit(String key, double amount) async {
    final current = getBalance(key);
    await _balances.put(key, current + amount);
  }

  Future<void> debit(String key, double amount) async {
    final current = getBalance(key);
    await _balances.put(key, (current - amount).clamp(0.0, double.infinity));
  }

  /// Distribute payment: admin gets commission% and seller gets remainder.
  Future<void> distributePayment(
    String sellerId,
    double amount,
    double commissionPercent,
  ) async {
    final commission = (amount * commissionPercent) / 100.0;
    final sellerAmount = amount - commission;
    await credit(AccountService.adminKey, commission);
    await credit(sellerId, sellerAmount);
  }
}
