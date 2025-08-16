import 'package:hive_flutter/hive_flutter.dart';
import '../models/user.dart';
import '../models/product.dart';
import '../models/order.dart';
import '../models/message.dart';
import '../models/report.dart';
import '../models/chat.dart';

class HiveService {
  static const usersBox = 'users';
  static const productsBox = 'products';
  static const ordersBox = 'orders';
  static const messagesBox = 'messages';
  static const reportsBox = 'reports';
  static const chatsBox = 'chats';
  static const balancesBox = 'balances';
  static const sessionBox = 'session';

  /// Initialize Hive and register adapters. Call early in app startup.
  static Future<void> init() async {
    await Hive.initFlutter();

    // Register adapters (generated files must exist)
    if (!Hive.isAdapterRegistered(0)) Hive.registerAdapter(UserAdapter());
    if (!Hive.isAdapterRegistered(1)) Hive.registerAdapter(ProductAdapter());
    if (!Hive.isAdapterRegistered(2)) Hive.registerAdapter(OrderAdapter());
    if (!Hive.isAdapterRegistered(3)) Hive.registerAdapter(MessageAdapter());
    if (!Hive.isAdapterRegistered(4)) Hive.registerAdapter(ReportAdapter());
    if (!Hive.isAdapterRegistered(5)) Hive.registerAdapter(ChatAdapter());

    // Open boxes
    await Hive.openBox<User>(usersBox);
    await Hive.openBox<Product>(productsBox);
    await Hive.openBox<Order>(ordersBox);
    await Hive.openBox<Message>(messagesBox);
    await Hive.openBox<Report>(reportsBox);
    await Hive.openBox<Chat>(chatsBox);

    // Balances box holds simple key->double balances for admin and sellers
    await Hive.openBox<double>(balancesBox);

    // Session box stores current user id (string)
    await Hive.openBox<String>(sessionBox);
  }

  /// Close all opened boxes.
  static Future<void> dispose() async {
    await Hive.close();
  }
}
