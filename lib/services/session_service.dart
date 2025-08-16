import 'package:hive/hive.dart';
import 'hive_service.dart';

class SessionService {
  static const _key = 'current_user';
  final Box<String> _box = Hive.box<String>(HiveService.sessionBox);

  String? get currentUserId => _box.get(_key);

  Future<void> setCurrentUser(String userId) async {
    await _box.put(_key, userId);
  }

  Future<void> clear() async {
    await _box.delete(_key);
  }
}
