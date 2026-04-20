import 'package:flutter/foundation.dart';
import '../models/task.dart';
import '../models/schedule_item.dart';
import '../services/storage_service.dart';
import '../services/ai_service.dart';

enum GenerateStatus { idle, loading, success, error }

class ScheduleProvider extends ChangeNotifier {
  final StorageService _storage;
  final _ai = AiService();

  List<Task> _tasks = [];
  List<ScheduleItem> _schedule = [];
  GenerateStatus _status = GenerateStatus.idle;
  String? _errorMessage;

  ScheduleProvider(this._storage) {
    _tasks = _storage.loadTasks();
    _schedule = _storage.loadSchedule();
  }

  List<Task> get tasks => List.unmodifiable(_tasks);
  List<ScheduleItem> get schedule => List.unmodifiable(_schedule);
  GenerateStatus get generateStatus => _status;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _status == GenerateStatus.loading;

  List<Task> get pendingTasks =>
      _tasks.where((t) => !t.isCompleted).toList();

  // ── CRUD Tasks ────────────────────────────────────────────────

  Future<void> addTask(Task task) async {
    _tasks.add(task);
    await _storage.saveTasks(_tasks);
    notifyListeners();
  }

  Future<void> updateTask(Task updated) async {
    final idx = _tasks.indexWhere((t) => t.id == updated.id);
    if (idx == -1) return;
    _tasks[idx] = updated;
    await _storage.saveTasks(_tasks);
    notifyListeners();
  }

  Future<void> deleteTask(String id) async {
    _tasks.removeWhere((t) => t.id == id);
    _schedule.removeWhere((s) => s.task.id == id);
    await _storage.saveTasks(_tasks);
    await _storage.saveSchedule(_schedule);
    notifyListeners();
  }

  Future<void> toggleComplete(String id) async {
    final idx = _tasks.indexWhere((t) => t.id == id);
    if (idx == -1) return;
    _tasks[idx] =
        _tasks[idx].copyWith(isCompleted: !_tasks[idx].isCompleted);
    await _storage.saveTasks(_tasks);
    notifyListeners();
  }

  // ── Generate Schedule ─────────────────────────────────────────

  Future<void> generateSchedule({DateTime? startTime}) async {
    if (pendingTasks.isEmpty) {
      _errorMessage = 'Tidak ada tugas yang perlu dijadwalkan.';
      _status = GenerateStatus.error;
      notifyListeners();
      return;
    }

    _status = GenerateStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final start = startTime ?? _defaultStart();
      _schedule = await _ai.generateSchedule(
        tasks: pendingTasks,
        startTime: start,
      );
      await _storage.saveSchedule(_schedule);
      _status = GenerateStatus.success;
    } catch (e) {
      _errorMessage = e.toString();
      _status = GenerateStatus.error;
    }

    notifyListeners();
  }

  void clearSchedule() {
    _schedule = [];
    _status = GenerateStatus.idle;
    _storage.saveSchedule(_schedule);
    notifyListeners();
  }

  void resetStatus() {
    _status = GenerateStatus.idle;
    _errorMessage = null;
    notifyListeners();
  }

  DateTime _defaultStart() {
    final now = DateTime.now();
    final today8 = DateTime(now.year, now.month, now.day, 8);
    return now.isBefore(today8) ? today8 : now;
  }
}