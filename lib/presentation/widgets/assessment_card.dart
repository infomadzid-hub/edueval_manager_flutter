import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/utils/status_calculator.dart';
import '../../domain/entities/assessment.dart';
import 'status_badge.dart';

class AssessmentCard extends StatelessWidget {
  final Assessment assessment;
  final VoidCallback onTap;

  const AssessmentCard({
    super.key,
    required this.assessment,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dateStr = DateFormat('dd/MM/yyyy').format(assessment.date);

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      assessment.title,
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  StatusBadge(status: assessment.liveStatus),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  _MiniChip(icon: Icons.category_outlined, label: assessment.type),
                  _MiniChip(icon: Icons.menu_book_outlined, label: assessment.subject),
                  _MiniChip(icon: Icons.groups_outlined, label: assessment.group),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Icon(Icons.event_outlined, size: 16, color: scheme.onSurfaceVariant),
                  const SizedBox(width: 4),
                  Text(dateStr, style: Theme.of(context).textTheme.bodySmall),
                  const SizedBox(width: 14),
                  Icon(Icons.schedule, size: 16, color: scheme.onSurfaceVariant),
                  const SizedBox(width: 4),
                  Text(formatTimeOfDay(assessment.startTime),
                      style: Theme.of(context).textTheme.bodySmall),
                  const SizedBox(width: 14),
                  Icon(Icons.timelapse, size: 16, color: scheme.onSurfaceVariant),
                  const SizedBox(width: 4),
                  Text('${assessment.durationMinutes} min',
                      style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Text(
                    'Grading: /${assessment.gradingScale}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(width: 14),
                  Text(
                    'Coefficient: ${assessment.coefficient}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _MiniChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withOpacity(0.6),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: scheme.onSurfaceVariant),
          const SizedBox(width: 4),
          Text(label, style: Theme.of(context).textTheme.labelSmall),
        ],
      ),
    );
  }
}
