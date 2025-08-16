import 'package:hive/hive.dart';

part 'chat.g.dart';

@HiveType(typeId: 5)
class Chat extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String chatId;

  @HiveField(2)
  String senderId;

  @HiveField(3)
  String receiverId;

  @HiveField(4)
  String message;

  @HiveField(5)
  DateTime timestamp;

  @HiveField(6)
  bool reported;

  Chat({
    required this.id,
    required this.chatId,
    required this.senderId,
    required this.receiverId,
    required this.message,
    required this.timestamp,
    required this.reported,
  });
}
