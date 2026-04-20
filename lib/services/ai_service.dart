import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:uuid/uuid.dart';
import '../models/task.dart';
import '../models/schedule_item.dart';

class AiService {
  static String get _apiKey =>
      dotenv.env['OPENROUTER_API_KEY'] ?? '';

  static const _baseUrl =
      'https://openrouter.ai/api/v1/chat/completions';
  static const _model = 'openai/gpt-4o-mini';

  Future<List<ScheduleItem>> generateSchedule({
    required List<Task> tasks,
    required DateTime startTime,
  }) async {
    if (tasks.isEmpty) return [];
    if (_apiKey.isEmpty || _apiKey == 'your_api_key_here') {
      throw Exception(
          'API key belum diisi. Isi OPENROUTER_API_KEY di file .env');
    }

    final prompt = _buildPrompt(tasks, startTime);

    final response = await http.post(
      Uri.parse(_baseUrl),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $_apiKey',
        'HTTP-Referer': 'https://ai-schedule-app.local',
      },
      body: jsonEncode({
        'model': _model,
        'messages': [
          {
            'role': 'system',
            'content':
                'You are a scheduling assistant. Given a list of tasks, '
                    'create an optimized daily schedule in JSON. '
                    'Sort by: urgent > high > medium > low priority. '
                    'Return ONLY a valid JSON array, no explanation, no markdown.',
          },
          {'role': 'user', 'content': prompt},
        ],
        'temperature': 0.2,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception(
          'AI error ${response.statusCode}: ${response.body}');
    }

    final data =
        jsonDecode(response.body) as Map<String, dynamic>;
    final content = (data['choices'] as List)
        .first['message']['content'] as String;

    return _parseSchedule(content, tasks);
  }

  String _buildPrompt(List<Task> tasks, DateTime startTime) {
    final list = tasks.asMap().entries.map((e) {
      final t = e.value;
      final dl = t.deadline != null
          ? ', deadline: ${t.deadline!.toIso8601String().split('T').first}'
          : '';
      return '${e.key}: title="${t.title}", '
          'duration=${t.durationMinutes}min, '
          'priority=${t.priority.name}$dl';
    }).join('\n');

    return '''
Schedule these tasks starting from ${startTime.toIso8601String()}:
$list

Return JSON array:
[{"taskIndex":0,"startTime":"ISO8601","endTime":"ISO8601"},...]
Only tasks, no breaks included.
''';
  }

  List<ScheduleItem> _parseSchedule(
      String content, List<Task> tasks) {
    final cleaned = content
        .replaceAll(RegExp(r'```json\s*'), '')
        .replaceAll(RegExp(r'```\s*'), '')
        .trim();

    final list = jsonDecode(cleaned) as List<dynamic>;
    final uuid = const Uuid();

    return (list.map((e) {
      final map = e as Map<String, dynamic>;
      final idx = (map['taskIndex'] as num).toInt();
      if (idx < 0 || idx >= tasks.length) return null;
      return ScheduleItem(
        id: uuid.v4(),
        task: tasks[idx],
        startTime: DateTime.parse(map['startTime'] as String),
        endTime: DateTime.parse(map['endTime'] as String),
      );
    }).whereType<ScheduleItem>().toList())
      ..sort((a, b) => a.startTime.compareTo(b.startTime));
  }
}