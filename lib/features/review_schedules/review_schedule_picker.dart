import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/formatting/review_schedule_labels.dart';
import '../../app/widgets/choice_tile.dart';
import '../../application/groups/group_providers.dart';
import '../../application/review_schedules/review_schedule_providers.dart';
import '../../domain/review_schedules/review_schedule.dart';
import '../../l10n/generated/app_localizations.dart';
import 'review_schedules_screen.dart';

/// What the review schedule picker returns.
sealed class ReviewSchedulePick {
  const ReviewSchedulePick();
}

/// An existing review schedule, by id.
class ExistingReviewSchedulePick extends ReviewSchedulePick {
  const ExistingReviewSchedulePick(this.reviewScheduleId);

  final int reviewScheduleId;
}

/// A review schedule to create.
class NewReviewSchedulePick extends ReviewSchedulePick {
  const NewReviewSchedulePick();
}

/// Bottom sheet listing the review schedules, with "New review schedule" at the end; returns
/// what was tapped, or `null` when dismissed.
Future<ReviewSchedulePick?> showReviewSchedulePicker(
  BuildContext context, {
  required List<ReviewSchedule> reviewSchedules,
  required int selectedReviewScheduleId,
}) => showModalBottomSheet<ReviewSchedulePick>(
  context: context,
  showDragHandle: true,
  isScrollControlled: true,
  builder: (context) {
    final strings = AppLocalizations.of(context);
    return SafeArea(
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
            child: Text(
              strings.reviewSchedulePickerTitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          for (final reviewSchedule in reviewSchedules)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: ChoiceTile(
                label: strings.reviewScheduleName(reviewSchedule),
                detail: strings.reviewScheduleStepsSummary(reviewSchedule),
                isSelected: selectedReviewScheduleId == reviewSchedule.id,
                onTap: () =>
                    Navigator.of(context)
                        .pop(ExistingReviewSchedulePick(reviewSchedule.id)),
              ),
            ),
          const SizedBox(height: 4),
          OutlinedButton.icon(
            onPressed: () =>
                Navigator.of(context).pop(const NewReviewSchedulePick()),
            icon: const Icon(Icons.add),
            label: Text(strings.reviewSchedulesNew),
          ),
        ],
      ),
    );
  },
);

/// Lets the user pick the review schedule of a group: the group follows the one tapped,
/// or a new one once it is saved.
Future<void> chooseGroupReviewSchedule(
  BuildContext context,
  WidgetRef ref,
  int groupId,
) async {
  final catalog = await ref.read(reviewScheduleCatalogProvider.future);
  if (!context.mounted) {
    return;
  }
  final pick = await showReviewSchedulePicker(
    context,
    reviewSchedules: catalog.reviewSchedulesById.values.toList(),
    selectedReviewScheduleId: catalog.reviewScheduleForGroup(groupId).id,
  );
  if (!context.mounted) {
    return;
  }
  final reviewScheduleId = switch (pick) {
    ExistingReviewSchedulePick(:final reviewScheduleId) => reviewScheduleId,
    NewReviewSchedulePick() => await openReviewScheduleEditor(
      context,
      ref
          .read(reviewScheduleServiceProvider)
          .newDraft(AppLocalizations.of(context).reviewScheduleNewName),
    ),
    null => null,
  };
  if (reviewScheduleId != null) {
    await ref
        .read(groupServiceProvider)
        .setReviewSchedule(groupId, reviewScheduleId);
  }
}
