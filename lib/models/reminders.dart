import 'package:flutter/material.dart';

class Reminder {
  final int? id;
  final TimeOfDay time;
  final List<bool> days;
  final bool repeatWeekly;

  Reminder({
    this.id,
    required this.time,
    required this.days,
    required this.repeatWeekly,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'hour': time.hour,
      'minute': time.minute,
      'days': days.map((d) => d ? '1' : '0').join(','),
      'repeatWeekly': repeatWeekly ? 1 : 0,
    };
  }

  factory Reminder.fromMap(Map<String, dynamic> map) {
    return Reminder(
      id: map['id'],
      time: TimeOfDay(hour: map['hour'], minute: map['minute']),
      days: (map['days'] as String).split(',').map((d) => d == '1').toList(),
      repeatWeekly: map['repeatWeekly'] == 1,
    );
  }
}

extension ReminderCopyWith on Reminder {
  Reminder copyWith({
    int? id,
    TimeOfDay? time,
    List<bool>? days,
    bool? repeatWeekly,
  }) {
    return Reminder(
      id: id ?? this.id,
      time: time ?? this.time,
      days: days ?? List.of(this.days),
      repeatWeekly: repeatWeekly ?? this.repeatWeekly,
    );
  }
}
