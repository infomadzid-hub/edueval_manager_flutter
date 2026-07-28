import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../domain/entities/assessment.dart';
import '../../providers/assessment_providers.dart';
import '../../widgets/assessment_form.dart';

class CreateAssessmentScreen extends ConsumerStatefulWidget {
  const CreateAssessmentScreen({super.key});

  @override
  ConsumerState<CreateAssessmentScreen> createState() =>
      _CreateAssessmentScreenState();
}

class _CreateAssessmentScreenState
    extends ConsumerState<CreateAssessmentScreen> {
  bool _isSubmitting = false;

  Future<void> _handleSubmit(Assessment assessment) async {
    setState(() => _isSubmitting = true);
    try {
      await ref
          .read(assessmentListProvider.notifier)
          .createAssessment(assessment);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Assessment created successfully.')),
      );
      context.pop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to create assessment: $e')),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('New Assessment')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: AssessmentForm(
            submitLabel: 'Create Assessment',
            isSubmitting: _isSubmitting,
            onSubmit: _handleSubmit,
            onCancel: () => context.pop(),
          ),
        ),
      ),
    );
  }
}
