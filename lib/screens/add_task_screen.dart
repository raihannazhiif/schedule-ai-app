import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/task.dart';
import '../providers/schedule_provider.dart';

class AddTaskScreen extends StatefulWidget {
  final Task? task;
  const AddTaskScreen({super.key, this.task});

  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _descCtrl;
  late int _duration;
  late Priority _priority;
  DateTime? _deadline;
  bool _isSaving = false;

  late final AnimationController _animCtrl;
  late final Animation<double> _fadeAnim;

  static const _bg      = Color(0xFF0B1120);
  static const _cardBg  = Color(0xFF151E30);
  static const _accent  = Color(0xFF6366F1);
  static const _accentL = Color(0xFF818CF8);

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: widget.task?.title ?? '');
    _descCtrl  = TextEditingController(text: widget.task?.description ?? '');
    _duration  = widget.task?.durationMinutes ?? 60;
    _priority  = widget.task?.priority ?? Priority.medium;
    _deadline  = widget.task?.deadline;

    _animCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 350));
    _fadeAnim =
        CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut);
    _animCtrl.forward();
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _animCtrl.dispose();
    super.dispose();
  }

  // ── Helpers ───────────────────────────────────────────────────

  String _fmtDur(int m) {
    final h = m ~/ 60, r = m % 60;
    if (h > 0 && r > 0) return '${h}j ${r}m';
    if (h > 0) return '$h jam';
    return '$m menit';
  }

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

  // ── Actions ───────────────────────────────────────────────────

  Future<void> _pickDeadline() async {
    final picked = await showDatePicker(
      context: context,
      initialDate:
          _deadline ?? DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (ctx, child) => Theme(
        data: ThemeData.dark().copyWith(
          colorScheme: const ColorScheme.dark(
            primary: _accent,
            onPrimary: Colors.white,
            surface: Color(0xFF1E293B),
            onSurface: Colors.white,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _deadline = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    final task = Task(
      id: widget.task?.id,
      title: _titleCtrl.text.trim(),
      description: _descCtrl.text.trim().isEmpty
          ? null
          : _descCtrl.text.trim(),
      durationMinutes: _duration,
      priority: _priority,
      deadline: _deadline,
      isCompleted: widget.task?.isCompleted ?? false,
    );

    final prov = context.read<ScheduleProvider>();
    if (widget.task == null) {
      await prov.addTask(task);
    } else {
      await prov.updateTask(task);
    }

    if (!mounted) return;
    setState(() => _isSaving = false);
    Navigator.pop(context, task);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(widget.task == null
            ? 'Tugas "${task.title}" ditambahkan!'
            : 'Tugas "${task.title}" diperbarui!'),
        backgroundColor: const Color(0xFF22C55E),
        behavior: SnackBarBehavior.floating,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  // ── Build ─────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: FadeTransition(
        opacity: _fadeAnim,
        child: SafeArea(
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                _topBar(),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
                    children: [
                      _titleCard(),
                      _descCard(),
                      _durationCard(),
                      _priorityCard(),
                      _deadlineCard(),
                      const SizedBox(height: 12),
                      _saveBtn(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _card({required Widget child}) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: _cardBg,
          borderRadius: BorderRadius.circular(16),
          border:
              Border.all(color: Colors.white.withOpacity(0.07), width: 0.5),
        ),
        child: child,
      );

  Widget _lbl(String t) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(t.toUpperCase(),
            style: const TextStyle(
                color: Colors.white38,
                fontSize: 11,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.7)),
      );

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
              icon: const Icon(Icons.close_rounded, color: Colors.white70),
              onPressed: () => Navigator.pop(context),
              splashRadius: 20,
            ),
            const SizedBox(width: 4),
            Text(
              widget.task == null ? 'Tambah Tugas' : 'Edit Tugas',
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.3),
            ),
          ],
        ),
      );

  Widget _titleCard() => _card(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _lbl('Judul Tugas'),
            TextFormField(
              controller: _titleCtrl,
              style:
                  const TextStyle(color: Colors.white, fontSize: 15),
              decoration: const InputDecoration(
                hintText: 'Masukkan judul tugas...',
                hintStyle:
                    TextStyle(color: Colors.white24, fontSize: 15),
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Judul wajib diisi'
                  : null,
            ),
          ],
        ),
      );

  Widget _descCard() => _card(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _lbl('Deskripsi'),
            TextField(
              controller: _descCtrl,
              maxLines: 3,
              style:
                  const TextStyle(color: Colors.white, fontSize: 14),
              decoration: const InputDecoration(
                hintText: 'Tambahkan detail... (opsional)',
                hintStyle:
                    TextStyle(color: Colors.white24, fontSize: 14),
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ],
        ),
      );

  Widget _durationCard() => _card(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _lbl('Durasi Estimasi'),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                RichText(
                  text: TextSpan(children: [
                    TextSpan(
                      text: '$_duration',
                      style: const TextStyle(
                          color: _accentL,
                          fontSize: 22,
                          fontWeight: FontWeight.w700),
                    ),
                    const TextSpan(
                      text: '  menit',
                      style: TextStyle(
                          color: Colors.white38, fontSize: 13),
                    ),
                  ]),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: _accent.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(99),
                    border: Border.all(
                        color: _accent.withOpacity(0.3), width: 0.5),
                  ),
                  child: Text(
                    _fmtDur(_duration),
                    style: const TextStyle(
                        color: _accentL,
                        fontSize: 12,
                        fontWeight: FontWeight.w500),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                activeTrackColor: _accent,
                inactiveTrackColor: Colors.white10,
                thumbColor: _accent,
                overlayColor: _accent.withOpacity(0.15),
                trackHeight: 3,
                thumbShape: const RoundSliderThumbShape(
                    enabledThumbRadius: 8),
              ),
              child: Slider(
                value: _duration.toDouble(),
                min: 15,
                max: 480,
                divisions: 31,
                onChanged: (v) =>
                    setState(() => _duration = v.round()),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: const [
                Text('15m',
                    style: TextStyle(
                        color: Colors.white24, fontSize: 11)),
                Text('8 jam',
                    style: TextStyle(
                        color: Colors.white24, fontSize: 11)),
              ],
            ),
          ],
        ),
      );

  Widget _priorityCard() => _card(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _lbl('Prioritas'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: Priority.values.map((p) {
                final sel = _priority == p;
                final col = _priorityColor(p);
                return GestureDetector(
                  onTap: () => setState(() => _priority = p),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: sel
                          ? col.withOpacity(0.18)
                          : col.withOpacity(0.07),
                      borderRadius: BorderRadius.circular(99),
                      border: Border.all(
                        color: sel ? col : col.withOpacity(0.25),
                        width: sel ? 1.5 : 0.5,
                      ),
                    ),
                    child: Text(
                      _priorityLabel(p),
                      style: TextStyle(
                        color:
                            sel ? col : col.withOpacity(0.55),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      );

  Widget _deadlineCard() => _card(
        child: GestureDetector(
          onTap: _pickDeadline,
          behavior: HitTestBehavior.opaque,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _lbl('Deadline (Opsional)'),
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: _accent.withOpacity(0.14),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.calendar_today_rounded,
                        color: _accentL, size: 17),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _deadline != null
                          ? DateFormat('d MMMM yyyy', 'id_ID')
                              .format(_deadline!)
                          : 'Pilih tanggal deadline',
                      style: TextStyle(
                        color: _deadline != null
                            ? Colors.white
                            : Colors.white38,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  if (_deadline != null)
                    GestureDetector(
                      onTap: () =>
                          setState(() => _deadline = null),
                      child: const Icon(Icons.close_rounded,
                          color: Colors.white38, size: 18),
                    )
                  else
                    const Icon(Icons.chevron_right_rounded,
                        color: Colors.white24, size: 20),
                ],
              ),
            ],
          ),
        ),
      );

  Widget _saveBtn() => SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: _isSaving ? null : _save,
          style: ElevatedButton.styleFrom(
            backgroundColor: _accent,
            disabledBackgroundColor: _accent.withOpacity(0.4),
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16)),
            elevation: 0,
          ),
          child: _isSaving
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                      color: Colors.white, strokeWidth: 2),
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.check_rounded,
                        color: Colors.white, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      widget.task == null
                          ? 'Simpan Tugas'
                          : 'Simpan Perubahan',
                      style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                          letterSpacing: -0.2),
                    ),
                  ],
                ),
        ),
      );
}