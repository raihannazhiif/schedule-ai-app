import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/schedule_provider.dart';
import 'schedule_view_screen.dart';

class GenerateScreen extends StatefulWidget {
  const GenerateScreen({super.key});

  @override
  State<GenerateScreen> createState() => _GenerateScreenState();
}

class _GenerateScreenState extends State<GenerateScreen> {
  static const _bg      = Color(0xFF0B1120);
  static const _cardBg  = Color(0xFF151E30);
  static const _accent  = Color(0xFF6366F1);
  static const _accentL = Color(0xFF818CF8);

  TimeOfDay _startTime = const TimeOfDay(hour: 8, minute: 0);

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _startTime,
      builder: (ctx, child) => Theme(
        data: ThemeData.dark().copyWith(
          colorScheme: const ColorScheme.dark(
            primary: _accent,
            onPrimary: Colors.white,
            surface: Color(0xFF1E293B),
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _startTime = picked);
  }

  Future<void> _generate() async {
    final now   = DateTime.now();
    final start = DateTime(
        now.year, now.month, now.day, _startTime.hour, _startTime.minute);

    final prov = context.read<ScheduleProvider>();
    await prov.generateSchedule(startTime: start);

    if (!mounted) return;

    if (prov.generateStatus == GenerateStatus.success) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const ScheduleViewScreen()),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(prov.errorMessage ?? 'Gagal generate jadwal'),
          backgroundColor: Colors.red.shade700,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12)),
          margin: const EdgeInsets.all(16),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Column(
          children: [
            _topBar(),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  const SizedBox(height: 8),
                  _infoCard(),
                  const SizedBox(height: 4),
                  _taskSummary(),
                  _timePicker(),
                  const SizedBox(height: 12),
                  _generateBtn(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _topBar() => Container(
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
            const SizedBox(width: 4),
            const Text('Generate Jadwal',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.3)),
          ],
        ),
      );

  Widget _infoCard() => Container(
        padding: const EdgeInsets.all(16),
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: _accent.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
          border:
              Border.all(color: _accent.withOpacity(0.25), width: 0.5),
        ),
        child: const Row(
          children: [
            Icon(Icons.auto_awesome, color: _accentL, size: 20),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                'AI akan membuat jadwal optimal berdasarkan prioritas dan durasi tugas Anda.',
                style: TextStyle(color: Colors.white70, fontSize: 13),
              ),
            ),
          ],
        ),
      );

  Widget _taskSummary() => Consumer<ScheduleProvider>(
        builder: (_, prov, __) => _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _lbl('Tugas yang akan dijadwalkan'),
              const SizedBox(height: 10),
              ...prov.pendingTasks.take(5).map(
                    (t) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: const BoxDecoration(
                                color: _accentL,
                                shape: BoxShape.circle),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(t.title,
                                style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 13),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis),
                          ),
                          Text('${t.durationMinutes}m',
                              style: const TextStyle(
                                  color: Colors.white38,
                                  fontSize: 12)),
                        ],
                      ),
                    ),
                  ),
              if (prov.pendingTasks.length > 5)
                Text('+ ${prov.pendingTasks.length - 5} tugas lainnya',
                    style: const TextStyle(
                        color: Colors.white38, fontSize: 12)),
              if (prov.pendingTasks.isEmpty)
                const Text('Tidak ada tugas pending',
                    style:
                        TextStyle(color: Colors.white38, fontSize: 13)),
            ],
          ),
        ),
      );

  Widget _timePicker() => _card(
        child: GestureDetector(
          onTap: _pickTime,
          behavior: HitTestBehavior.opaque,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _lbl('Mulai Jadwal'),
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: _accent.withOpacity(0.14),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.access_time_rounded,
                        color: _accentL, size: 18),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    _startTime.format(context),
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600),
                  ),
                  const Spacer(),
                  const Icon(Icons.chevron_right_rounded,
                      color: Colors.white24, size: 20),
                ],
              ),
            ],
          ),
        ),
      );

  Widget _generateBtn() => Consumer<ScheduleProvider>(
        builder: (_, prov, __) => SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: prov.isLoading || prov.pendingTasks.isEmpty
                ? null
                : _generate,
            style: ElevatedButton.styleFrom(
              backgroundColor: _accent,
              disabledBackgroundColor: _accent.withOpacity(0.35),
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              elevation: 0,
            ),
            child: prov.isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                        color: Colors.white, strokeWidth: 2),
                  )
                : const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.auto_awesome,
                          color: Colors.white, size: 18),
                      SizedBox(width: 8),
                      Text('Generate dengan AI',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w600)),
                    ],
                  ),
          ),
        ),
      );

  Widget _card({required Widget child}) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: _cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
              color: Colors.white.withOpacity(0.07), width: 0.5),
        ),
        child: child,
      );

  Widget _lbl(String t) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(t.toUpperCase(),
            style: const TextStyle(
                color: Colors.white38,
                fontSize: 11,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.7)),
      );
}