import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/formatting/interval_labels.dart';
import '../../app/formatting/review_schedule_labels.dart';
import '../../app/theme/alambic_colors.dart';
import '../../app/widgets/compact_button.dart';
import '../../app/widgets/interval_chip.dart';
import '../../app/widgets/section_label.dart';
import '../../app/widgets/surface_panel.dart';
import '../../application/groups/group_providers.dart';
import '../../application/review_schedules/review_schedule_providers.dart';
import '../../domain/review_schedules/review_schedule.dart';
import '../../l10n/generated/app_localizations.dart';
import '../review_schedules/review_schedule_picker.dart';
import '../review_schedules/review_schedules_screen.dart';

/// The review schedule followed by the cards of the group, with its reminders. Its name
/// opens the choice of another review schedule or of a new one, "Edit" its editor;
/// either applies at once, without "Save".
class DistillationReviewScheduleSection extends ConsumerWidget {
  const DistillationReviewScheduleSection({required this.groupId, super.key});

  final int groupId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);
    final colors = AlambicColors.of(context);
    final catalog = ref.watch(reviewScheduleCatalogProvider).value;
    final group = ref.watch(groupSummaryProvider(groupId))?.group;
    if (catalog == null || group == null) {
      return const SizedBox.shrink();
    }
    final reviewSchedule = catalog.reviewScheduleForGroup(groupId);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionLabel(strings.cardReviewSchedule),
        SurfacePanel(
          children: [
            _nameRow(context, ref, strings, colors, reviewSchedule),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 10,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final interval in reviewSchedule.intervals)
                        IntervalChip(label: strings.intervalLabel(interval)),
                    ],
                  ),
                  Text(
                    strings.reviewScheduleFailureSummary(
                      strings.failureSummary(reviewSchedule.failureBehavior),
                    ),
                    style: TextStyle(fontSize: 14, color: colors.textSecondary),
                  ),
                  CompactButton(
                    label: strings.reviewScheduleEdit,
                    onPressed: () =>
                        openReviewScheduleEditor(context, reviewSchedule),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// The name of the review schedule, which opens the choice of another one.
  Widget _nameRow(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations strings,
    AlambicColors colors,
    ReviewSchedule reviewSchedule,
  ) => InkWell(
    onTap: () => chooseGroupReviewSchedule(context, ref, groupId),
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56),
      child: Row(
        spacing: 8,
        children: [
          Expanded(
            child: Text(
              strings.reviewScheduleName(reviewSchedule),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
          ),
          Icon(Icons.chevron_right, color: colors.textSecondary),
        ],
      ),
    ),
  );
}
