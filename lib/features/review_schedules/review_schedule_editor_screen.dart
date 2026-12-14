import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/formatting/interval_labels.dart';
import '../../app/widgets/section_label.dart';
import '../../app/formatting/review_schedule_labels.dart';
import '../../application/review_schedules/review_schedule_providers.dart';
import '../../domain/review_schedules/review_schedule.dart';
import '../../l10n/generated/app_localizations.dart';
import 'failure_choice.dart';
import 'step_dialog.dart';
import 'step_timeline.dart';

/// Creates or edits a review schedule. Changes are kept in a draft until saved, then
/// the screen closes with the id of the review schedule.
class ReviewScheduleEditorScreen extends ConsumerStatefulWidget {
  const ReviewScheduleEditorScreen({
    required this.initialReviewSchedule,
    super.key,
  });

  /// A review schedule with id 0 is created on save; any other is updated.
  final ReviewSchedule initialReviewSchedule;

  @override
  ConsumerState<ReviewScheduleEditorScreen> createState() =>
      _ReviewScheduleEditorScreenState();
}

class _ReviewScheduleEditorScreenState
    extends ConsumerState<ReviewScheduleEditorScreen> {
  late ReviewSchedule _draft = widget.initialReviewSchedule;
  final TextEditingController _nameController = TextEditingController();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // A shipped review schedule shows its name in the language of the interface. The
    // draft keeps the stored name until the field is edited.
    if (_nameController.text.isEmpty) {
      _nameController.text = AppLocalizations.of(context)
          .reviewScheduleName(widget.initialReviewSchedule);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _update(ReviewSchedule Function(ReviewSchedule draft) change) =>
      setState(() => _draft = change(_draft));

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(strings.reviewScheduleName(_draft)),
        actions: [
          TextButton(onPressed: _save, child: Text(strings.commonSave)),
        ],
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            _nameField(strings),
            const SizedBox(height: 24),
            _stepsSection(strings),
            const SizedBox(height: 24),
            _failureSection(strings),
          ],
        ),
      ),
    );
  }

  Widget _nameField(AppLocalizations strings) => TextField(
    controller: _nameController,
    decoration: InputDecoration(labelText: strings.reviewScheduleEditorName),
    textCapitalization: TextCapitalization.sentences,
    onChanged: (name) => _update((draft) => draft.copyWith(name: name)),
  );

  Widget _stepsSection(AppLocalizations strings) {
    final intervals = _draft.intervals;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionLabel(strings.reviewScheduleEditorSteps),
        const SizedBox(height: 4),
        StepTimeline(
          labels: [for (final step in intervals) strings.intervalLabel(step)],
          removeTooltip: strings.reviewScheduleEditorRemoveStep,
          onRemove: intervals.length > 1 ? _removeStep : null,
        ),
        const SizedBox(height: 8),
        ActionChip(
          avatar: const Icon(Icons.add, size: 18),
          label: Text(strings.reviewScheduleEditorAddStep),
          onPressed: _addStep,
        ),
      ],
    );
  }

  Widget _failureSection(AppLocalizations strings) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      SectionLabel(strings.reviewScheduleEditorOnFailure),
      FailureChoice(
        selected: _draft.failureBehavior,
        onSelected: (value) =>
            _update((draft) => draft.copyWith(failureBehavior: value)),
      ),
    ],
  );

  Future<void> _addStep() async {
    final step = await showStepDialog(context);
    if (step != null) {
      _update((draft) => draft.withStep(step.normalized));
    }
  }

  void _removeStep(int index) => _update((draft) => draft.withoutStep(index));

  Future<void> _save() async {
    final strings = AppLocalizations.of(context);
    if (_draft.name.trim().isEmpty) {
      _showMessage(strings.reviewScheduleEditorNameRequired);
      return;
    }
    final reviewScheduleId = await ref
        .read(reviewScheduleServiceProvider)
        .save(_draft.copyWith(name: _draft.name.trim()));
    if (mounted) {
      Navigator.of(context).pop(reviewScheduleId);
    }
  }

  void _showMessage(String message) =>
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
}
