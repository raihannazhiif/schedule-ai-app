import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/task.dart';
import '../providers/schedule_provider.dart';
import '../widgets/task_card.dart';
import 'add_task_screen.dart';
import 'generate_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const _bg     = Color(0xFF0B1120);
  static const _cardBg = Color(0xFF151E30);
  static const _accent = Color(0xFF6366F1);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Column(
          children: [
            _header(context),
            _stats(),
            _sectionTitle(),
            Expanded(child: _taskList(context)),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openAdd(context),
        backgroundColor: _accent,
        elevation: 0,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text('Tambah Tugas',
            style: TextStyle(
                color: Colors.white, fontWeight: FontWeight.w600)),
      ),
    );
  }

  Widget _header(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
        child: Row(
          children: [
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Smart Planner',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.5)),
                  SizedBox(height: 2),
                  Text('Kelola tugas dengan AI',
                      style:
                          TextStyle(color: Colors.white38, fontSize: 13)),
                ],
              ),
            ),
            GestureDetector(
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(
                      builder: (_) => const GenerateScreen())),
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: _accent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.auto_awesome,
                        color: Colors.white, size: 16),
                    SizedBox(width: 6),
                    Text('Generate',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ),
          ],
        ),
      );

  Widget _stats() => Consumer<ScheduleProvider>(
        builder: (_, prov, __) {
          final total   = prov.tasks.length;
          final done    = prov.tasks.where((t) => t.isCompleted).length;
          final pending = total - done;
          return Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Row(
              children: [
                _statCard('Total', '$total', const Color(0xFF6366F1)),
                const SizedBox(width: 10),
                _statCard('Pending', '$pending', const Color(0xFFFCD34D)),
                const SizedBox(width: 10),
                _statCard('Selesai', '$done', const Color(0xFF6EE7B7)),
              ],
            ),
          );
        },
      );

  Widget _statCard(String label, String value, Color color) =>
      Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: _cardBg,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
                color: Colors.white.withOpacity(0.06), width: 0.5),
          ),
          child: Column(
            children: [
              Text(value,
                  style: TextStyle(
                      color: color,
                      fontSize: 22,
                      fontWeight: FontWeight.w700)),
              const SizedBox(height: 2),
              Text(label,
                  style: const TextStyle(
                      color: Colors.white38, fontSize: 11)),
            ],
          ),
        ),
      );

  Widget _sectionTitle() => const Padding(
        padding: EdgeInsets.fromLTRB(20, 0, 20, 10),
        child: Align(
          alignment: Alignment.centerLeft,
          child: Text('Daftar Tugas',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600)),
        ),
      );

  Widget _taskList(BuildContext context) =>
      Consumer<ScheduleProvider>(
        builder: (_, prov, __) {
          if (prov.tasks.isEmpty) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.checklist_rounded,
                      color: Colors.white12, size: 64),
                  SizedBox(height: 12),
                  Text('Belum ada tugas',
                      style: TextStyle(
                          color: Colors.white24, fontSize: 15)),
                  SizedBox(height: 4),
                  Text('Tap + untuk menambahkan',
                      style: TextStyle(
                          color: Colors.white12, fontSize: 12)),
                ],
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
            itemCount: prov.tasks.length,
            itemBuilder: (_, i) {
              final task = prov.tasks[i];
              return TaskCard(
                task: task,
                onTap: () => _openAdd(context, task: task),
                onToggle: () =>
                    context.read<ScheduleProvider>().toggleComplete(task.id),
                onDelete: () =>
                    context.read<ScheduleProvider>().deleteTask(task.id),
              );
            },
          );
        },
      );

  void _openAdd(BuildContext context, {Task? task}) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => AddTaskScreen(task: task)),
    );
  }
}