import 'package:flutter/material.dart';
import '../../core/utils/status_calculator.dart';
import '../../domain/entities/assessment.dart';

/// Data-layer representation of [Assessment], responsible for converting
/// to/from the SQLite row format.
class AssessmentModel extends Assessment {
  const AssessmentModel({
    super.id,
    required super.title,
    required super.type,
    required super.subject,
    required super.group,
    required super.date,
    required super.startTime,
    required super.durationMinutes,
    required super.gradingScale,
    required super.coefficient,
    super.description,
    required super.createdAt,
  });

  factory AssessmentModel.fromEntity(Assessment a) {
    return AssessmentModel(
      id: a.id,
      title: a.title,
      type: a.type,
      subject: a.subject,
      group: a.group,
      date: a.date,
      startTime: a.startTime,
      durationMinutes: a.durationMinutes,
      gradingScale: a.gradingScale,
      coefficient: a.coefficient,
      description: a.description,
      createdAt: a.createdAt,
    );
  }

  factory AssessmentModel.fromMap(Map<String, dynamic> map) {
    return AssessmentModel(
      id: map['id'] as int?,
      title: map['title'] as String,
      type: map['type'] as String,
      subject: map['subject'] as String,
      group: map['group_name'] as String,
      date: DateTime.parse(map['date'] as String),
      startTime: timeOfDayFromString(map['start_time'] as String),
      durationMinutes: map['duration_minutes'] as int,
      gradingScale: map['grading_scale'] as int,
      coefficient: (map['coefficient'] as num).toDouble(),
      description: map['description'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  Map<String, dynamic> toMap({bool includeId = true}) {
    final map = <String, dynamic>{
      'title': title,
      'type': type,
      'subject': subject,
      'group_name': group,
      'date': date.toIso8601String(),
      'start_time': timeOfDayToStorageString(startTime),
      'duration_minutes': durationMinutes,
      'grading_scale': gradingScale,
      'coefficient': coefficient,
      'description': description,
      'created_at': createdAt.toIso8601String(),
    };
    if (includeId && id != null) {
      map['id'] = id;
    }
    return map;
  }
}
