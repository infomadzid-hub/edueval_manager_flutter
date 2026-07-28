/// Centralized constants for the EduEval Manager application.
///
/// Keeping these lists here (rather than hardcoded in screens) makes it easy
/// to later back them with a real "Subjects" / "Groups" management module.
class AppConstants {
  AppConstants._();

  static const String appName = 'EduEval Manager';

  // Demo / simulated auth credentials.
  static const String demoEmail = 'admin@edueval.com';
  static const String demoPassword = 'admin123';

  static const String prefsHasLaunchedKey = 'has_launched_before';
  static const String prefsIsLoggedInKey = 'is_logged_in';
  static const String prefsThemeModeKey = 'theme_mode';

  static const List<String> assessmentTypes = [
    'Exam',
    'Assignment',
    'Test',
    'Quiz',
    'Continuous Assessment',
    'Practical Assessment',
  ];

  /// Filter options shown on the Assessments list (includes "All").
  static const List<String> assessmentFilters = [
    'All',
    'Exam',
    'Assignment',
    'Test',
    'Quiz',
    'Continuous Assessment',
    'Practical Assessment',
  ];

  static const List<String> subjects = [
    'Cybersecurity',
    'Computer Networks',
    'Programming',
    'Database',
    'Operating Systems',
    'Artificial Intelligence',
    'Mobile Development',
  ];

  static const List<String> groups = [
    'Bachelor 3 Computer Science',
    'Master 1 Cybersecurity',
    'Master 2 Cybersecurity',
    'Group A',
    'Group B',
  ];

  static const List<int> durationOptionsMinutes = [30, 60, 90, 120, 180];

  static const List<int> gradingScaleOptions = [20, 40, 100];

  // Assessment statuses.
  static const String statusScheduled = 'Scheduled';
  static const String statusInProgress = 'In Progress';
  static const String statusCompleted = 'Completed';

  static const List<String> sortOptions = [
    'Newest first',
    'Oldest first',
    'Title A-Z',
    'Title Z-A',
  ];
}
