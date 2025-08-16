import 'package:uuid/uuid.dart';
import '../models/user.dart';
import '../repositories/user_repository.dart';

class AuthService {
  final UserRepository _userRepo = UserRepository();
  final _uuid = const Uuid();

  Future<void> registerBuyer(User user) async {
    user.role = 'buyer';
    user.status = 'active';
    user.id = _uuid.v4();
    await _userRepo.add(user);
  }

  Future<void> registerSeller(User user) async {
    user.role = 'seller';
    user.status = 'pending'; // requires admin approval
    user.id = _uuid.v4();
    await _userRepo.add(user);
  }

  Future<void> approveSeller(String sellerId, String adminId) async {
    final seller = _userRepo.getById(sellerId);
    if (seller == null) return;
    seller.status = 'active';
    seller.approvedBy = adminId;
    await seller.save();
  }

  User? getUser(String id) => _userRepo.getById(id);

  Future<void> addDirectUser(User user) async {
    if (user.id.isEmpty) user.id = _uuid.v4();
    await _userRepo.add(user);
  }
}
