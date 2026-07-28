import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../providers/assessment_providers.dart';
import '../../widgets/assessment_card.dart';
import '../../widgets/dashboard_stat_card.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(assessmentListProvider);
    final stats = ref.watch(dashboardStatsProvider);
    final upcoming = ref.watch(upcomingAssessmentsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.read(assessmentListProvider.notifier).refresh(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/create-assessment'),
        icon: const Icon(Icons.add),
        label: const Text('Create Assessment'),
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(assessmentListProvider.notifier).refresh(),
        child: statsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, st) => Center(child: Text('Error loading data: $err')),
          data: (_) => ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
            children: [
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.5,
                children: [
                  DashboardStatCard(
                    label: 'Total assessments',
                    value: stats.total,
                    icon: Icons.dashboard_customize_outlined,
                  ),
                  DashboardStatCard(
                    label: 'Upcoming',
                    value: stats.upcoming,
                    icon: Icons.upcoming_outlined,
                    color: Colors.blue,
                  ),
                  DashboardStatCard(
                    label: 'Exams',
                    value: stats.exams,
                    icon: Icons.school_outlined,
                    color: Colors.deepPurple,
                  ),
                  DashboardStatCard(
                    label: 'Assignments',
                    value: stats.assignments,
                    icon: Icons.assignment_outlined,
                    color: Colors.teal,
                  ),
                  DashboardStatCard(
                    label: 'Tests',
                    value: stats.tests,
                    icon: Icons.quiz_outlined,
                    color: Colors.orange,
                  ),
                  DashboardStatCard(
                    label: 'Quizzes',
                    value: stats.quizzes,
                    icon: Icons.psychology_outlined,
                    color: Colors.pink,
                  ),
                  DashboardStatCard(
                    label: 'Completed',
                    value: stats.completed,
                    icon: Icons.check_circle_outline,
                    color: Colors.green,
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Text(
                'Upcoming Assessments',
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              if (upcoming.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Center(
                    child: Text(
                      'No upcoming assessments.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                )
              else
                ...upcoming.map(
                  (a) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: AssessmentCard(
                      assessment: a,
                      onTap: () => context.push('/assessment-details/${a.id}'),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
