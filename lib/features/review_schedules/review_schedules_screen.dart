import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/formatting/review_schedule_labels.dart';
import '../../app/theme/alambic_colors.dart';
import '../../app/theme/alambic_theme.dart';
import '../../app/widgets/badge_label.dart';
import '../../app/widgets/compact_button.dart';
import '../../app/widgets/panel_row.dart';
import '../../app/widgets/settings_group.dart';
import '../../application/notifications/guard_providers.dart';
import '../../application/review_schedules/review_schedule_providers.dart';
import '../../domain/review_schedules/review_schedule.dart';
import '../../l10n/generated/app_localizations.dart';
import 'review_schedule_editor_screen.dart';

/// Every review schedule as a tile, reached from Settings, under the smoothing of the
/// due dates and with "New review schedule" at the end of the list.
class ReviewSchedulesScreen extends ConsumerWidget {
  const ReviewSchedulesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);
    final catalog = ref.watch(reviewScheduleCatalogProvider).value;
    final reviewSchedules =
        ref.watch(reviewSchedulesProvider).value ?? const <ReviewSchedule>[];
    return Scaffold(
      appBar: AppBar(title: Text(strings.reviewSchedulesTitle)),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            const _SmoothDueDatesSetting(),
            const SizedBox(height: 20),
            for (final reviewSchedule in reviewSchedules) ...[
              _ReviewScheduleTile(
                reviewSchedule: reviewSchedule,
                isGlobal: catalog?.globalReviewScheduleId == reviewSchedule.id,
              ),
              const SizedBox(height: 12),
            ],
            const SizedBox(height: 4),
            OutlinedButton.icon(
              onPressed: () => openReviewScheduleEditor(
                context,
                ref
                    .read(reviewScheduleServiceProvider)
                    .newDraft(strings.reviewScheduleNewName),
              ),
              icon: const Icon(Icons.add),
              label: Text(strings.reviewSchedulesNew),
            ),
          ],
        ),
      ),
    );
  }
}

/// "Lisser les échéances", for every review schedule: a long interval may move by a
/// few days to a less busy day.
class _SmoothDueDatesSetting extends ConsumerWidget {
  const _SmoothDueDatesSetting();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);
    final guards = ref.watch(notificationGuardsProvider).value;
    if (guards == null) {
      return const SizedBox.shrink();
    }
    return SettingsGroup(
      children: [
        PanelRow(
          title: strings.guardsSmoothDueDates,
          subtitle: strings.guardsSmoothDueDatesHint,
          trailing: Switch(
            value: guards.smoothDueDates,
            onChanged: (enabled) => ref
                .read(notificationSettingsServiceProvider)
                .saveGuards(guards.copyWith(smoothDueDates: enabled)),
          ),
        ),
      ],
    );
  }
}

/// Opens the editor of [reviewSchedule]; returns its id once saved, `null` when left
/// without saving.
Future<int?> openReviewScheduleEditor(
  BuildContext context,
  ReviewSchedule reviewSchedule,
) => Navigator.of(context).push(
  MaterialPageRoute<int>(
    builder: (context) =>
        ReviewScheduleEditorScreen(initialReviewSchedule: reviewSchedule),
  ),
);

/// Name, steps and failure behaviour of a review schedule, with "Edit" and "Make
/// default" and a menu of the less frequent actions. The global review schedule shows
/// the "Default" badge instead of the "Make default" button, and cannot be
/// deleted.
class _ReviewScheduleTile extends ConsumerWidget {
  const _ReviewScheduleTile({
    required this.reviewSchedule,
    required this.isGlobal,
  });

  final ReviewSchedule reviewSchedule;
  final bool isGlobal;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);
    final colors = AlambicColors.of(context);
    final detailStyle = TextStyle(fontSize: 14, color: colors.textSecondary);
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 8, 16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            spacing: 8,
            children: [
              Expanded(
                child: Text(
                  strings.reviewScheduleName(reviewSchedule),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (isGlobal) BadgeLabel(strings.reviewScheduleGlobalBadge),
              _menu(context, ref, strings),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4,
              children: [
                Text(
                  strings.reviewScheduleStepsSummary(reviewSchedule),
                  style: detailStyle,
                ),
                Text(
                  strings.reviewScheduleFailureSummary(
                    strings.failureSummary(reviewSchedule.failureBehavior),
                  ),
                  style: detailStyle,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            spacing: 8,
            children: [
              CompactButton(
                label: strings.reviewScheduleEdit,
                onPressed: () =>
                    openReviewScheduleEditor(context, reviewSchedule),
              ),
              if (!isGlobal)
                CompactButton(
                  label: strings.reviewScheduleMakeDefault,
                  onPressed: () => ref
                      .read(reviewScheduleServiceProvider)
                      .setGlobalReviewSchedule(reviewSchedule.id),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _menu(BuildContext context, WidgetRef ref, AppLocalizations strings) =>
      PopupMenuButton<void>(
        tooltip: strings.reviewScheduleActions(
          strings.reviewScheduleName(reviewSchedule),
        ),
        itemBuilder: (context) => [
          PopupMenuItem(
            padding: AlambicTheme.menuItemPadding,
            onTap: () => _duplicate(context, ref),
            child: Row(
              spacing: 10,
              children: [
                const Icon(Icons.copy_outlined, size: 20),
                Text(strings.reviewScheduleDuplicate),
              ],
            ),
          ),
          if (!isGlobal)
            PopupMenuItem(
              padding: AlambicTheme.menuItemPadding,
              onTap: () => _confirmDelete(context, ref, reviewSchedule),
              child: Row(
                spacing: 10,
                children: [
                  Icon(
                    Icons.delete_outline,
                    size: 20,
                    color: Theme.of(context).colorScheme.error,
                  ),
                  Text(
                    strings.commonDelete,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ],
              ),
            ),
        ],
      );

  Future<void> _duplicate(BuildContext context, WidgetRef ref) async {
    final strings = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final copyName = strings.reviewScheduleCopyName(
      strings.reviewScheduleName(reviewSchedule),
    );
    await ref
        .read(reviewScheduleServiceProvider)
        .duplicate(reviewSchedule, copyName);
    messenger.showSnackBar(
      SnackBar(content: Text(strings.reviewScheduleDuplicated(copyName))),
    );
  }
}

/// Tells how many groups chose the review schedule and move to the default one, then
/// deletes it once confirmed.
Future<void> _confirmDelete(
  BuildContext context,
  WidgetRef ref,
  ReviewSchedule reviewSchedule,
) async {
  final strings = AppLocalizations.of(context);
  final catalog = await ref.read(reviewScheduleCatalogProvider.future);
  if (!context.mounted) {
    return;
  }
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(
        strings.reviewScheduleDeleteConfirmTitle(
          strings.reviewScheduleName(reviewSchedule),
        ),
      ),
      content: Text(
        strings.reviewScheduleDeleteConfirmBody(
          catalog.groupCountFollowing(reviewSchedule.id),
          strings.reviewScheduleName(catalog.globalReviewSchedule),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(strings.commonCancel),
        ),
        TextButton(
          style: TextButton.styleFrom(
            foregroundColor: Theme.of(context).colorScheme.error,
          ),
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(strings.commonDelete),
        ),
      ],
    ),
  );
  if (confirmed == true) {
    await ref.read(reviewScheduleServiceProvider).delete(reviewSchedule.id);
  }
}
