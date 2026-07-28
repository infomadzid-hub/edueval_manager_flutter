import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../domain/entities/assessment.dart';
import '../../providers/assessment_providers.dart';
import '../../widgets/assessment_form.dart';

class EditAssessmentScreen extends ConsumerStatefulWidget {
  final int assessmentId;
  const EditAssessmentScreen({super.key, required this.assessmentId});

  @override
  ConsumerState<EditAssessmentScreen> createState() =>
      _EditAssessmentScreenState();
}

class _EditAssessmentScreenState extends ConsumerState<EditAssessmentScreen> {
  bool _isSubmitting = false;

  Future<void> _handleSubmit(Assessment assessment) async {
    setState(() => _isSubmitting = true);
    try {
      await ref
          .read(assessmentListProvider.notifier)
          .updateAssessment(assessment);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Assessment updated successfully.')),
      );
      context.pop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update assessment: $e')),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final assessment = ref.watch(assessmentByIdProvider(widget.assessmentId));

    return Scaffold(
      appBar: AppBar(title: const Text('Edit Assessment')),
      body: SafeArea(
        child: assessment == null
            ? const Center(child: Text('Assessment not found.'))
            : SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: AssessmentForm(
                  initial: assessment,
                  submitLabel: 'Save Changes',
                  isSubmitting: _isSubmitting,
                  onSubmit: _handleSubmit,
                  onCancel: () => context.pop(),
                ),
              ),
      ),
    );
  }
}
