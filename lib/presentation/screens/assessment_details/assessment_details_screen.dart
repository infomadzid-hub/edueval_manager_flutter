import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/utils/status_calculator.dart';
import '../../providers/assessment_providers.dart';
import '../../widgets/status_badge.dart';

class AssessmentDetailsScreen extends ConsumerWidget {
  final int assessmentId;
  const AssessmentDetailsScreen({super.key, required this.assessmentId});

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete assessment'),
        content: const Text('Are you sure you want to delete this assessment?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton.tonal(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref
          .read(assessmentListProvider.notifier)
          .deleteAssessment(assessmentId);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Assessment deleted successfully.')),
        );
        context.go('/assessments');
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncList = ref.watch(assessmentListProvider);
    final assessment = ref.watch(assessmentByIdProvider(assessmentId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Assessment Details'),
        actions: assessment == null
            ? null
            : [
                IconButton(
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () =>
                      context.push('/edit-assessment/$assessmentId'),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => _confirmDelete(context, ref),
                ),
              ],
      ),
      body: asyncList.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, st) => Center(child: Text('Error: $err')),
        data: (_) {
          if (assessment == null) {
            return const Center(child: Text('Assessment not found.'));
          }

          final rows = <_DetailRow>[
            _DetailRow(Icons.title, 'Title', assessment.title),
            _DetailRow(Icons.category_outlined, 'Type', assessment.type),
            _DetailRow(Icons.menu_book_outlined, 'Subject', assessment.subject),
            _DetailRow(Icons.groups_outlined, 'Group', assessment.group),
            _DetailRow(Icons.event_outlined, 'Date',
                DateFormat('dd/MM/yyyy').format(assessment.date)),
            _DetailRow(Icons.schedule_outlined, 'Start time',
                formatTimeOfDay(assessment.startTime)),
            _DetailRow(Icons.timelapse_outlined, 'Duration',
                '${assessment.durationMinutes} minutes'),
            _DetailRow(Icons.grade_outlined, 'Grading scale',
                '/${assessment.gradingScale}'),
            _DetailRow(Icons.exposure_outlined, 'Coefficient',
                '${assessment.coefficient}'),
            if (assessment.description != null &&
                assessment.description!.isNotEmpty)
              _DetailRow(
                  Icons.notes_outlined, 'Description', assessment.description!),
          ];

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          assessment.title,
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                      StatusBadge(status: assessment.liveStatus),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Column(
                    children: [
                      for (final row in rows)
                        ListTile(
                          leading: Icon(row.icon),
                          title: Text(row.label),
                          subtitle: Text(row.value),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => context.pop(),
                      icon: const Icon(Icons.arrow_back),
                      label: const Text('Back'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () =>
                          context.push('/edit-assessment/$assessmentId'),
                      icon: const Icon(Icons.edit_outlined),
                      label: const Text('Edit'),
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _DetailRow {
  final IconData icon;
  final String label;
  final String value;
  const _DetailRow(this.icon, this.label, this.value);
}
