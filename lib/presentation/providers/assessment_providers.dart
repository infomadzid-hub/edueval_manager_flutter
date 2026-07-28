import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../data/repositories/assessment_repository_impl.dart';
import '../../domain/entities/assessment.dart';
import '../../domain/repositories/assessment_repository.dart';

final assessmentRepositoryProvider = Provider<AssessmentRepository>((ref) {
  return AssessmentRepositoryImpl();
});

/// Holds the full, unfiltered list of assessments loaded from the local
/// database. All CRUD operations go through this notifier so every screen
/// observing it refreshes automatically.
class AssessmentListNotifier extends AsyncNotifier<List<Assessment>> {
  AssessmentRepository get _repo => ref.read(assessmentRepositoryProvider);

  @override
  Future<List<Assessment>> build() async {
    await _repo.insertDemoDataIfNeeded();
    return _repo.getAll();
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = AsyncData(await _repo.getAll());
  }

  Future<int> createAssessment(Assessment assessment) async {
    final id = await _repo.create(assessment);
    await refresh();
    return id;
  }

  Future<void> updateAssessment(Assessment assessment) async {
    await _repo.update(assessment);
    await refresh();
  }

  Future<void> deleteAssessment(int id) async {
    await _repo.delete(id);
    await refresh();
  }
}

final assessmentListProvider =
    AsyncNotifierProvider<AssessmentListNotifier, List<Assessment>>(
  AssessmentListNotifier.new,
);

/// --- Search / Filter / Sort state ---

final searchQueryProvider = StateProvider<String>((ref) => '');
final filterTypeProvider = StateProvider<String>((ref) => 'All');
final sortOptionProvider =
    StateProvider<String>((ref) => AppConstants.sortOptions.first);

/// Combines the raw list with search + filter + sort into what the
/// Assessments screen should actually render.
final filteredAssessmentsProvider = Provider<List<Assessment>>((ref) {
  final asyncList = ref.watch(assessmentListProvider);
  final list = asyncList.value ?? const <Assessment>[];

  final query = ref.watch(searchQueryProvider).trim().toLowerCase();
  final filterType = ref.watch(filterTypeProvider);
  final sortOption = ref.watch(sortOptionProvider);

  var result = list.where((a) {
    final matchesQuery = query.isEmpty ||
        a.title.toLowerCase().contains(query) ||
        a.subject.toLowerCase().contains(query) ||
        a.group.toLowerCase().contains(query);
    final matchesFilter = filterType == 'All' || a.type == filterType;
    return matchesQuery && matchesFilter;
  }).toList();

  switch (sortOption) {
    case 'Oldest first':
      result.sort((a, b) => a.startDateTime.compareTo(b.startDateTime));
      break;
    case 'Title A-Z':
      result.sort(
          (a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
      break;
    case 'Title Z-A':
      result.sort(
          (a, b) => b.title.toLowerCase().compareTo(a.title.toLowerCase()));
      break;
    case 'Newest first':
    default:
      result.sort((a, b) => b.startDateTime.compareTo(a.startDateTime));
      break;
  }

  return result;
});

/// Looks up a single assessment by id from the already-loaded list.
final assessmentByIdProvider = Provider.family<Assessment?, int>((ref, id) {
  final list = ref.watch(assessmentListProvider).value ?? const [];
  for (final a in list) {
    if (a.id == id) return a;
  }
  return null;
});

class DashboardStats {
  final int total;
  final int exams;
  final int assignments;
  final int tests;
  final int quizzes;
  final int upcoming;
  final int completed;

  const DashboardStats({
    this.total = 0,
    this.exams = 0,
    this.assignments = 0,
    this.tests = 0,
    this.quizzes = 0,
    this.upcoming = 0,
    this.completed = 0,
  });
}

final dashboardStatsProvider = Provider<DashboardStats>((ref) {
  final list = ref.watch(assessmentListProvider).value ?? const [];

  int exams = 0, assignments = 0, tests = 0, quizzes = 0;
  int upcoming = 0, completed = 0;

  for (final a in list) {
    switch (a.type) {
      case 'Exam':
        exams++;
        break;
      case 'Assignment':
        assignments++;
        break;
      case 'Test':
        tests++;
        break;
      case 'Quiz':
        quizzes++;
        break;
    }

    final status = a.liveStatus;
    if (status == AppConstants.statusScheduled) {
      upcoming++;
    } else if (status == AppConstants.statusCompleted) {
      completed++;
    }
  }

  return DashboardStats(
    total: list.length,
    exams: exams,
    assignments: assignments,
    tests: tests,
    quizzes: quizzes,
    upcoming: upcoming,
    completed: completed,
  );
});

/// The next upcoming (Scheduled) assessments, soonest first, for the
/// Dashboard's "Upcoming Assessments" section.
final upcomingAssessmentsProvider = Provider<List<Assessment>>((ref) {
  final list = ref.watch(assessmentListProvider).value ?? const [];
  final upcoming =
      list.where((a) => a.liveStatus == AppConstants.statusScheduled).toList()
        ..sort((a, b) => a.startDateTime.compareTo(b.startDateTime));
  return upcoming.take(5).toList();
});
