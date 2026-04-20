import 'package:json_annotation/json_annotation.dart';
import 'package:uuid/uuid.dart';
import 'task.dart';

part 'schedule_item.g.dart';

@JsonSerializable()
class ScheduleItem {
  final String id;
  final Task task;
  final DateTime startTime;
  final DateTime endTime;

  ScheduleItem({
    String? id,
    required this.task,
    required this.startTime,
    required this.endTime,
  }) : id = id ?? const Uuid().v4();

  factory ScheduleItem.fromJson(Map<String, dynamic> json) =>
      _$ScheduleItemFromJson(json);
  Map<String, dynamic> toJson() => _$ScheduleItemToJson(this);
}