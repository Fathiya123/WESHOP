import 'package:hive/hive.dart';
import '../models/user.dart';
import '../services/hive_service.dart';

class UserRepository {
  final Box<User> _box = Hive.box<User>(HiveService.usersBox);

  List<User> getAll() => _box.values.toList();

  User? getById(String id) => _box.get(id);

  Future<void> add(User user) async {
    await _box.put(user.id, user);
  }

  Future<void> update(User user) async {
    await user.save();
  }

  Future<void> delete(String id) async {
    await _box.delete(id);
  }
}
