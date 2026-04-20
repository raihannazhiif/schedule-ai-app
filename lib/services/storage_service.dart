import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/task.dart';
import '../models/schedule_item.dart';

class StorageService {
  static const _tasksKey = 'tasks';
  static const _scheduleKey = 'schedule';

  late SharedPreferences _prefs;

  /// Wajib dipanggil sekali di main() sebelum runApp
  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // ── Tasks ────────────────────────────────────────────────────

  List<Task> loadTasks() {
    final raw = _prefs.getString(_tasksKey);
    if (raw == null) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => Task.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveTasks(List<Task> tasks) async {
    await _prefs.setString(
      _tasksKey,
      jsonEncode(tasks.map((t) => t.toJson()).toList()),
    );
  }

  // ── Schedule ─────────────────────────────────────────────────

  List<ScheduleItem> loadSchedule() {
    final raw = _prefs.getString(_scheduleKey);
    if (raw == null) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => ScheduleItem.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveSchedule(List<ScheduleItem> items) async {
    await _prefs.setString(
      _scheduleKey,
      jsonEncode(items.map((i) => i.toJson()).toList()),
    );
  }

  Future<void> clearAll() async {
    await _prefs.remove(_tasksKey);
    await _prefs.remove(_scheduleKey);
  }
}