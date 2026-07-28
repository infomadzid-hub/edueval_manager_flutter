import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_constants.dart';
import '../../domain/entities/assessment.dart';
import '../../domain/repositories/assessment_repository.dart';
import '../database/app_database.dart';
import '../models/assessment_model.dart';

class AssessmentRepositoryImpl implements AssessmentRepository {
  final AppDatabase _appDatabase;

  AssessmentRepositoryImpl({AppDatabase? appDatabase})
      : _appDatabase = appDatabase ?? AppDatabase.instance;

  @override
  Future<List<Assessment>> getAll() async {
    final db = await _appDatabase.database;
    final rows = await db.query(
      AppDatabase.assessmentsTable,
      orderBy: 'date DESC, start_time DESC',
    );
    return rows.map((row) => AssessmentModel.fromMap(row)).toList();
  }

  @override
  Future<Assessment?> getById(int id) async {
    final db = await _appDatabase.database;
    final rows = await db.query(
      AppDatabase.assessmentsTable,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return AssessmentModel.fromMap(rows.first);
  }

  @override
  Future<int> create(Assessment assessment) async {
    final db = await _appDatabase.database;
    final model = AssessmentModel.fromEntity(assessment);
    return db.insert(
      AppDatabase.assessmentsTable,
      model.toMap(includeId: false),
    );
  }

  @override
  Future<void> update(Assessment assessment) async {
    if (assessment.id == null) {
      throw ArgumentError('Cannot update an assessment without an id');
    }
    final db = await _appDatabase.database;
    final model = AssessmentModel.fromEntity(assessment);
    await db.update(
      AppDatabase.assessmentsTable,
      model.toMap(includeId: false),
      where: 'id = ?',
      whereArgs: [assessment.id],
    );
  }

  @override
  Future<void> delete(int id) async {
    final db = await _appDatabase.database;
    await db.delete(
      AppDatabase.assessmentsTable,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Inserts the demo dataset exactly once, tracked via SharedPreferences,
  /// so re-launching the app never duplicates rows.
  @override
  Future<void> insertDemoDataIfNeeded() async {
    final prefs = await SharedPreferences.getInstance();
    final alreadySeeded =
        prefs.getBool(AppConstants.prefsHasLaunchedKey) ?? false;
    if (alreadySeeded) return;

    final now = DateTime.now();
    final demo = <Assessment>[
      Assessment(
        title: 'Final Cybersecurity Exam',
        type: 'Exam',
        subject: 'Cybersecurity',
        group: 'Master 1 Cybersecurity',
        date: DateTime(now.year, now.month, now.day).add(const Duration(days: 5)),
        startTime: const TimeOfDay(hour: 8, minute: 0),
        durationMinutes: 180,
        gradingScale: 20,
        coefficient: 3,
        description:
            'Final assessment covering cybersecurity fundamentals, threat '
            'detection, incident response, and security monitoring.',
        createdAt: now,
      ),
      Assessment(
        title: 'Computer Networks Test',
        type: 'Test',
        subject: 'Computer Networks',
        group: 'Bachelor 3 Computer Science',
        date: DateTime(now.year, now.month, now.day).add(const Duration(days: 2)),
        startTime: const TimeOfDay(hour: 10, minute: 30),
        durationMinutes: 60,
        gradingScale: 20,
        coefficient: 2,
        description:
            'Test covering TCP/IP, routing, switching, and network '
            'troubleshooting.',
        createdAt: now,
      ),
      Assessment(
        title: 'Kotlin and Mobile Development Quiz',
        type: 'Quiz',
        subject: 'Mobile Development',
        group: 'Group A',
        date: DateTime(now.year, now.month, now.day).add(const Duration(days: 1)),
        startTime: const TimeOfDay(hour: 14, minute: 0),
        durationMinutes: 30,
        gradingScale: 20,
        coefficient: 1,
        description: 'Quiz covering mobile application development concepts.',
        createdAt: now,
      ),
    ];

    for (final assessment in demo) {
      await create(assessment);
    }

    await prefs.setBool(AppConstants.prefsHasLaunchedKey, true);
  }
}
