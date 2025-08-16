import 'package:hive/hive.dart';
import '../models/message.dart';
import '../services/hive_service.dart';

class MessageRepository {
  final Box<Message> _box = Hive.box<Message>(HiveService.messagesBox);

  List<Message> getAll() => _box.values.toList();

  List<Message> getByChatId(String chatId) =>
      _box.values.where((m) => m.chatId == chatId).toList();

  Future<void> add(Message message) async {
    await _box.put(message.id, message);
  }

  Future<void> update(Message message) async {
    await message.save();
  }

  Future<void> delete(String id) async {
    await _box.delete(id);
  }
}
