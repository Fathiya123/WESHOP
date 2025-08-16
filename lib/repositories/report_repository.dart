import 'package:hive/hive.dart';
import '../models/report.dart';
import '../services/hive_service.dart';

class ReportRepository {
  final Box<Report> _box = Hive.box<Report>(HiveService.reportsBox);

  List<Report> getAll() => _box.values.toList();

  Report? getById(String id) => _box.get(id);

  Future<void> add(Report report) async {
    await _box.put(report.id, report);
  }

  Future<void> update(Report report) async {
    await report.save();
  }

  Future<void> delete(String id) async {
    await _box.delete(id);
  }
}
