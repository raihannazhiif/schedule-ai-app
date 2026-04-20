import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/schedule_item.dart';
import '../models/task.dart';
import '../providers/schedule_provider.dart';

class ScheduleViewScreen extends StatelessWidget {
  const ScheduleViewScreen({super.key});

  static const _bg     = Color(0xFF0B1120);
  static const _cardBg = Color(0xFF151E30);
  static const _accentL = Color(0xFF818CF8);

  Color _priorityColor(Priority p) {
    switch (p) {
      case Priority.low:    return const Color(0xFF6EE7B7);
      case Priority.medium: return const Color(0xFF93C5FD);
      case Priority.high:   return const Color(0xFFFCD34D);
      case Priority.urgent: return const Color(0xFFFCA5A5);
    }
  }

  String _priorityLabel(Priority p) {
    switch (p) {
      case Priority.low:    return 'Rendah';
      case Priority.medium: return 'Sedang';
      case Priority.high:   return 'Tinggi';
      case Priority.urgent: return 'Mendesak';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Column(
          children: [
            _topBar(context),
            Expanded(
              child: Consumer<ScheduleProvider>(
                builder: (_, prov, __) {
                  if (prov.schedule.isEmpty) {
                    return const Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.calendar_today_outlined,
                              color: Colors.white12, size: 64),
                          SizedBox(height: 12),
                          Text('Belum ada jadwal',
                              style: TextStyle(
                                  color: Colors.white24, fontSize: 15)),
                        ],
                      ),
                    );
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                    itemCount: prov.schedule.length,
                    itemBuilder: (_, i) =>
                        _scheduleCard(prov.schedule[i]),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _topBar(BuildContext context) => Container(
        padding: const EdgeInsets.fromLTRB(8, 10, 16, 10),
        decoration: BoxDecoration(
          border: Border(
              bottom: BorderSide(
                  color: Colors.white.withOpacity(0.07), width: 0.5)),
        ),
        child: Row(
          children: [
            IconButton(
              icon: const Icon(Icons.arrow_back_ios_new_rounded,
                  color: Colors.white70, size: 18),
              onPressed: () => Navigator.pop(context),
              splashRadius: 20,
            ),
            const Expanded(
              child: Text('Jadwal Hari Ini',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.3)),
            ),
            GestureDetector(
              onTap: () =>
                  context.read<ScheduleProvider>().clearSchedule(),
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                      color: Colors.red.withOpacity(0.25), width: 0.5),
                ),
                child: const Text('Reset',
                    style: TextStyle(
                        color: Colors.redAccent, fontSize: 12)),
              ),
            ),
          ],
        ),
      );

  Widget _scheduleCard(ScheduleItem item) {
    final color = _priorityColor(item.task.priority);
    final fmt   = DateFormat('HH:mm');
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 52,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(fmt.format(item.startTime),
                    style: const TextStyle(
                        color: _accentL,
                        fontSize: 12,
                        fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text(fmt.format(item.endTime),
                    style: const TextStyle(
                        color: Colors.white24, fontSize: 11)),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration:
                    BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              Container(width: 1.5, height: 56, color: Colors.white10),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: _cardBg,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                    color: Colors.white.withOpacity(0.07), width: 0.5),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(item.task.title,
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.w600)),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: color.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(99),
                          border: Border.all(
                              color: color.withOpacity(0.3), width: 0.5),
                        ),
                        child: Text(_priorityLabel(item.task.priority),
                            style: TextStyle(
                                color: color,
                                fontSize: 10,
                                fontWeight: FontWeight.w600)),
                      ),
                    ],
                  ),
                  if (item.task.description != null) ...[
                    const SizedBox(height: 4),
                    Text(item.task.description!,
                        style: const TextStyle(
                            color: Colors.white38, fontSize: 12),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis),
                  ],
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.timer_outlined,
                          color: Colors.white24, size: 13),
                      const SizedBox(width: 4),
                      Text('${item.task.durationMinutes} menit',
                          style: const TextStyle(
                              color: Colors.white38, fontSize: 11)),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}