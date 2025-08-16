import 'package:flutter/widgets.dart';
import 'hive_service.dart';

class Initializer {
  static Future<void> start() async {
    WidgetsFlutterBinding.ensureInitialized();
    await HiveService.init();
  }
}
