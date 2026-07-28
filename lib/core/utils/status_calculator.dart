import 'package:flutter/material.dart';
import '../constants/app_constants.dart';

/// Computes the live status of an assessment based on the current time.
///
/// The status is **never** trusted from a stored value — it is always
/// derived from [date] + [startTime] + [durationMinutes] versus "now".
/// This keeps the Dashboard, Assessments list and Details screen always
/// showing an accurate status, even if the app was closed for days.
String calculateAssessmentStatus({
  required DateTime date,
  required TimeOfDay startTime,
  required int durationMinutes,
  DateTime? now,
}) {
  final currentTime = now ?? DateTime.now();

  final start = DateTime(
    date.year,
    date.month,
    date.day,
    startTime.hour,
    startTime.minute,
  );
  final end = start.add(Duration(minutes: durationMinutes));

  if (currentTime.isBefore(start)) {
    return AppConstants.statusScheduled;
  } else if (currentTime.isBefore(end)) {
    return AppConstants.statusInProgress;
  } else {
    return AppConstants.statusCompleted;
  }
}

/// Parses a "HH:mm" 24-hour string into a [TimeOfDay].
TimeOfDay timeOfDayFromString(String value) {
  final parts = value.split(':');
  return TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
}

/// Serializes a [TimeOfDay] into a "HH:mm" 24-hour string for storage.
String timeOfDayToStorageString(TimeOfDay time) {
  final hh = time.hour.toString().padLeft(2, '0');
  final mm = time.minute.toString().padLeft(2, '0');
  return '$hh:$mm';
}

/// Formats a [TimeOfDay] as a friendly 12-hour string, e.g. "08:00 AM".
String formatTimeOfDay(TimeOfDay time) {
  final hour12 = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
  final period = time.period == DayPeriod.am ? 'AM' : 'PM';
  final mm = time.minute.toString().padLeft(2, '0');
  return '${hour12.toString().padLeft(2, '0')}:$mm $period';
}
