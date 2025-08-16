import 'package:hive/hive.dart';
import '../models/chat.dart';
import '../models/message.dart';
import '../services/hive_service.dart';

class ChatRepository {
  final Box<Chat> _chatBox = Hive.box<Chat>(HiveService.chatsBox);
  final Box<Message> _messageBox = Hive.box<Message>(HiveService.messagesBox);

  List<Chat> getAllChats() => _chatBox.values.toList();

  Chat? getChatById(String id) => _chatBox.get(id);

  Future<void> createChat(Chat chat) async {
    await _chatBox.put(chat.id, chat);
  }

  Future<void> sendMessage(Message message) async {
    await _messageBox.put(message.id, message);
    // Update chat's last message info if needed
  }

  List<Message> getMessagesForChat(String chatId) {
    return _messageBox.values.where((m) => m.chatId == chatId).toList();
  }
}
