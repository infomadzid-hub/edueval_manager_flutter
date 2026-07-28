import 'package:flutter/material.dart';
import '../../core/utils/status_calculator.dart';

/// Core business entity representing an assessment (exam, test, quiz,
/// assignment, continuous assessment or practical assessment).
///
/// Note: [status] is intentionally NOT stored — it is always derived via
/// [liveStatus] from [date] + [startTime] + [durationMinutes]. This avoids
/// ever showing a stale status.
@immutable
class Assessment {
  final int? id;
  final String title;
  final String type;
  final String subject;
  final String group;
  final DateTime date;
  final TimeOfDay startTime;
  final int durationMinutes;
  final int gradingScale;
  final double coefficient;
  final String? description;
  final DateTime createdAt;

  const Assessment({
    this.id,
    required this.title,
    required this.type,
    required this.subject,
    required this.group,
    required this.date,
    required this.startTime,
    required this.durationMinutes,
    required this.gradingScale,
    required this.coefficient,
    this.description,
    required this.createdAt,
  });

  /// The dynamically-computed status: Scheduled / In Progress / Completed.
  String get liveStatus => calculateAssessmentStatus(
        date: date,
        startTime: startTime,
        durationMinutes: durationMinutes,
      );

  DateTime get endDateTime => DateTime(
        date.year,
        date.month,
        date.day,
        startTime.hour,
        startTime.minute,
      ).add(Duration(minutes: durationMinutes));

  DateTime get startDateTime => DateTime(
        date.year,
        date.month,
        date.day,
        startTime.hour,
        startTime.minute,
      );

  Assessment copyWith({
    int? id,
    String? title,
    String? type,
    String? subject,
    String? group,
    DateTime? date,
    TimeOfDay? startTime,
    int? durationMinutes,
    int? gradingScale,
    double? coefficient,
    String? description,
    DateTime? createdAt,
    bool clearDescription = false,
  }) {
    return Assessment(
      id: id ?? this.id,
      title: title ?? this.title,
      type: type ?? this.type,
      subject: subject ?? this.subject,
      group: group ?? this.group,
      date: date ?? this.date,
      startTime: startTime ?? this.startTime,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      gradingScale: gradingScale ?? this.gradingScale,
      coefficient: coefficient ?? this.coefficient,
      description:
          clearDescription ? null : (description ?? this.description),
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
