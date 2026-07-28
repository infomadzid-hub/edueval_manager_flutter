import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utils/status_calculator.dart';
import '../../domain/entities/assessment.dart';
import 'custom_dropdown.dart';
import 'custom_text_field.dart';

/// Shared form for both "Create Assessment" and "Edit Assessment".
///
/// Handles its own validation state and, on submit, hands the caller a
/// fully-built [Assessment] (status is never asked for — it's derived).
class AssessmentForm extends StatefulWidget {
  final Assessment? initial;
  final String submitLabel;
  final bool isSubmitting;
  final void Function(Assessment assessment) onSubmit;
  final VoidCallback onCancel;

  const AssessmentForm({
    super.key,
    this.initial,
    required this.submitLabel,
    required this.onSubmit,
    required this.onCancel,
    this.isSubmitting = false,
  });

  @override
  State<AssessmentForm> createState() => _AssessmentFormState();
}

class _AssessmentFormState extends State<AssessmentForm> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _gradingScaleController;
  late final TextEditingController _coefficientController;

  String? _type;
  String? _subject;
  String? _group;
  DateTime? _date;
  TimeOfDay? _startTime;
  int? _durationMinutes;

  @override
  void initState() {
    super.initState();
    final a = widget.initial;
    _titleController = TextEditingController(text: a?.title ?? '');
    _descriptionController = TextEditingController(text: a?.description ?? '');
    _gradingScaleController =
        TextEditingController(text: (a?.gradingScale ?? 20).toString());
    _coefficientController =
        TextEditingController(text: (a?.coefficient ?? 1).toString());
    _type = a?.type;
    _subject = a?.subject;
    _group = a?.group;
    _date = a?.date;
    _startTime = a?.startTime;
    _durationMinutes = a?.durationMinutes;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _gradingScaleController.dispose();
    _coefficientController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? DateTime.now(),
      firstDate: DateTime(DateTime.now().year - 1),
      lastDate: DateTime(DateTime.now().year + 3),
    );
    if (picked != null) {
      setState(() => _date = picked);
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _startTime ?? const TimeOfDay(hour: 8, minute: 0),
    );
    if (picked != null) {
      setState(() => _startTime = picked);
    }
  }

  void _submit() {
    final isFormValid = _formKey.currentState?.validate() ?? false;

    if (_date == null) {
      _showSnack('Please select an assessment date.');
      return;
    }
    if (_startTime == null) {
      _showSnack('Please select a start time.');
      return;
    }
    if (_durationMinutes == null) {
      _showSnack('Please select a duration.');
      return;
    }
    if (!isFormValid) return;

    final gradingScale = int.tryParse(_gradingScaleController.text) ?? 0;
    final coefficient = double.tryParse(_coefficientController.text) ?? 0;

    final assessment = Assessment(
      id: widget.initial?.id,
      title: _titleController.text.trim(),
      type: _type!,
      subject: _subject!,
      group: _group!,
      date: _date!,
      startTime: _startTime!,
      durationMinutes: _durationMinutes!,
      gradingScale: gradingScale,
      coefficient: coefficient,
      description: _descriptionController.text.trim().isEmpty
          ? null
          : _descriptionController.text.trim(),
      createdAt: widget.initial?.createdAt ?? DateTime.now(),
    );

    widget.onSubmit(assessment);
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dateLabel =
        _date == null ? 'Select date' : DateFormat('dd/MM/yyyy').format(_date!);
    final timeLabel =
        _startTime == null ? 'Select start time' : formatTimeOfDay(_startTime!);

    // Live preview of the computed status, if we have enough info.
    String? livePreview;
    if (_date != null && _startTime != null && _durationMinutes != null) {
      livePreview = calculateAssessmentStatus(
        date: _date!,
        startTime: _startTime!,
        durationMinutes: _durationMinutes!,
      );
    }

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomTextField(
            controller: _titleController,
            label: 'Assessment title',
            hint: 'e.g. Final Cybersecurity Exam',
            prefixIcon: Icons.title,
            validator: (value) {
              final v = value?.trim() ?? '';
              if (v.isEmpty) return 'Assessment title is required.';
              if (v.length < 3) {
                return 'Title must be at least 3 characters.';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          CustomDropdown<String>(
            label: 'Assessment type',
            value: _type,
            items: AppConstants.assessmentTypes,
            itemLabel: (v) => v,
            icon: Icons.category_outlined,
            onChanged: (v) => setState(() => _type = v),
            validator: (v) => v == null ? 'Assessment type is required.' : null,
          ),
          const SizedBox(height: 16),
          CustomDropdown<String>(
            label: 'Subject',
            value: _subject,
            items: AppConstants.subjects,
            itemLabel: (v) => v,
            icon: Icons.menu_book_outlined,
            onChanged: (v) => setState(() => _subject = v),
            validator: (v) => v == null ? 'Subject is required.' : null,
          ),
          const SizedBox(height: 16),
          CustomDropdown<String>(
            label: 'Group',
            value: _group,
            items: AppConstants.groups,
            itemLabel: (v) => v,
            icon: Icons.groups_outlined,
            onChanged: (v) => setState(() => _group = v),
            validator: (v) => v == null ? 'Group is required.' : null,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _pickDate,
                  icon: const Icon(Icons.event_outlined),
                  label: Text(dateLabel, overflow: TextOverflow.ellipsis),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _pickTime,
                  icon: const Icon(Icons.schedule_outlined),
                  label: Text(timeLabel, overflow: TextOverflow.ellipsis),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          CustomDropdown<int>(
            label: 'Duration',
            value: _durationMinutes,
            items: AppConstants.durationOptionsMinutes,
            itemLabel: (v) => '$v minutes',
            icon: Icons.timelapse_outlined,
            onChanged: (v) => setState(() => _durationMinutes = v),
            validator: (v) =>
                (v == null || v <= 0) ? 'Duration must be greater than 0.' : null,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: CustomTextField(
                  controller: _gradingScaleController,
                  label: 'Grading scale',
                  prefixIcon: Icons.grade_outlined,
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    final n = int.tryParse(value ?? '');
                    if (n == null || n <= 0) {
                      return 'Must be > 0.';
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: CustomTextField(
                  controller: _coefficientController,
                  label: 'Coefficient',
                  prefixIcon: Icons.exposure_outlined,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  validator: (value) {
                    final n = double.tryParse(value ?? '');
                    if (n == null || n <= 0) {
                      return 'Must be > 0.';
                    }
                    return null;
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          CustomTextField(
            controller: _descriptionController,
            label: 'Description (optional)',
            hint: 'Additional details about this assessment',
            prefixIcon: Icons.notes_outlined,
            maxLines: 4,
          ),
          if (livePreview != null) ...[
            const SizedBox(height: 16),
            Row(
              children: [
                Icon(Icons.info_outline,
                    size: 18, color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Computed status will be: $livePreview',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 28),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed:
                      widget.isSubmitting ? null : widget.onCancel,
                  child: const Text('Cancel'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: ElevatedButton(
                  onPressed: widget.isSubmitting ? null : _submit,
                  child: widget.isSubmitting
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(widget.submitLabel),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
