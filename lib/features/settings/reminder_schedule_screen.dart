import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/formatting/clock_time_conversions.dart';
import '../../app/layout/scroll_padding.dart';
import '../../app/theme/alambic_colors.dart';
import '../../app/widgets/panel_row.dart';
import '../../app/widgets/segment_option.dart';
import '../../app/widgets/segmented_choice.dart';
import '../../app/widgets/settings_group.dart';
import '../../application/notifications/guard_providers.dart';
import '../../domain/notifications/notification_guards.dart';
import '../../domain/notifications/reminder_settings.dart';
import '../../domain/notifications/schedule_kind.dart';
import '../../domain/scheduling/clock_time.dart';
import '../../l10n/generated/app_localizations.dart';

/// "Horaire": a fixed time or a time range, for every group, then the quiet
/// hours. Each change is saved at once, except a range whose end would precede
/// its start: it is refused with a message.
class ReminderScheduleScreen extends ConsumerWidget {
  const ReminderScheduleScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);
    final colors = AlambicColors.of(context);
    final reminders = ref.watch(reminderSettingsProvider).value;
    return Scaffold(
      appBar: AppBar(title: Text(strings.scheduleTitle)),
      body: reminders == null
          ? const SizedBox.shrink()
          : ListView(
              padding: scrollPadding(
                context,
                const EdgeInsets.fromLTRB(20, 8, 20, 32),
              ),
              children: [
                SegmentedChoice<ScheduleKind>(
                  options: [
                    SegmentOption(
                      ScheduleKind.fixedTime,
                      strings.scheduleFixed,
                    ),
                    SegmentOption(
                      ScheduleKind.timeRange,
                      strings.scheduleRange,
                    ),
                  ],
                  selected: reminders.scheduleKind,
                  onSelected: (kind) =>
                      _save(ref, reminders.copyWith(scheduleKind: kind)),
                ),
                const SizedBox(height: 14),
                SettingsGroup(children: _timeRows(context, ref, reminders)),
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 10, 4, 0),
                  child: Text(
                    switch (reminders.scheduleKind) {
                      ScheduleKind.fixedTime => strings.scheduleHint,
                      ScheduleKind.timeRange =>
                        '${strings.scheduleRangeHint} ${strings.scheduleHint}',
                    },
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.4,
                      color: colors.textSecondary,
                    ),
                  ),
                ),
                _QuietHoursWarning(reminders),
                const SizedBox(height: 24),
                const _QuietHoursSetting(),
              ],
            ),
    );
  }

  List<Widget> _timeRows(
    BuildContext context,
    WidgetRef ref,
    ReminderSettings reminders,
  ) {
    final strings = AppLocalizations.of(context);
    return switch (reminders.scheduleKind) {
      ScheduleKind.fixedTime => [
        _timeRow(
          context,
          strings.scheduleFixedTime,
          reminders.fixedTime,
          (time) => _save(ref, reminders.copyWith(fixedTime: time)),
        ),
      ],
      ScheduleKind.timeRange => [
        _timeRow(
          context,
          strings.scheduleRangeStart,
          reminders.rangeStart,
          (time) =>
              _saveRange(context, ref, reminders.copyWith(rangeStart: time)),
        ),
        _timeRow(
          context,
          strings.scheduleRangeEnd,
          reminders.rangeEnd,
          (time) =>
              _saveRange(context, ref, reminders.copyWith(rangeEnd: time)),
        ),
      ],
    };
  }

  Future<void> _saveRange(
    BuildContext context,
    WidgetRef ref,
    ReminderSettings reminders,
  ) async {
    if (reminders.hasOrderedRange) {
      await _save(ref, reminders);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).scheduleRangeUnordered),
        ),
      );
    }
  }

  Future<void> _save(WidgetRef ref, ReminderSettings reminders) => ref
      .read(notificationSettingsServiceProvider)
      .saveReminderSettings(reminders);
}

Widget _timeRow(
  BuildContext context,
  String title,
  ClockTime time,
  ValueChanged<ClockTime> onPicked,
) => PanelRow(
  title: title,
  value: time.toString(),
  onTap: () async {
    final picked = await showTimePicker(
      context: context,
      initialTime: time.toTimeOfDay(),
    );
    if (picked != null) {
      onPicked(picked.toClockTime());
    }
  },
);

/// Says when the reminder time falls in the quiet hours, whose notifications
/// arrive at their end instead.
class _QuietHoursWarning extends ConsumerWidget {
  const _QuietHoursWarning(this.reminders);

  final ReminderSettings reminders;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final guards = ref.watch(notificationGuardsProvider).value;
    if (guards == null) {
      return const SizedBox.shrink();
    }
    final strings = AppLocalizations.of(context);
    final end = guards.quietEnd.toString();
    final String? message;
    if (reminders.spreadsOverRange) {
      message = guards.overlapsQuiet(reminders.rangeStart, reminders.rangeEnd)
          ? strings.scheduleQuietRange(end)
          : null;
    } else {
      message = guards.isQuiet(reminders.dailySlot)
          ? strings.scheduleQuietFixed(reminders.dailySlot.toString(), end)
          : null;
    }
    if (message == null) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 10, 4, 0),
      child: Text(
        message,
        style: TextStyle(
          fontSize: 13,
          height: 1.4,
          color: AlambicColors.of(context).textSecondary,
        ),
      ),
    );
  }
}

/// "Ne pas déranger": the quiet hours, which move a notification falling
/// inside to their end. They may span midnight, unlike a range.
class _QuietHoursSetting extends ConsumerWidget {
  const _QuietHoursSetting();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);
    final guards = ref.watch(notificationGuardsProvider).value;
    if (guards == null) {
      return const SizedBox.shrink();
    }
    Future<void> save(NotificationGuards guards) =>
        ref.read(notificationSettingsServiceProvider).saveGuards(guards);
    return SettingsGroup(
      children: [
        PanelRow(
          title: strings.guardsQuietHours,
          subtitle: strings.guardsQuietHoursHint,
          trailing: Switch(
            value: guards.quietHoursEnabled,
            onChanged: (enabled) =>
                save(guards.copyWith(quietHoursEnabled: enabled)),
          ),
        ),
        if (guards.quietHoursEnabled) ...[
          _timeRow(
            context,
            strings.guardsQuietFrom,
            guards.quietStart,
            (time) => save(guards.copyWith(quietStart: time)),
          ),
          _timeRow(
            context,
            strings.guardsQuietTo,
            guards.quietEnd,
            (time) => save(guards.copyWith(quietEnd: time)),
          ),
        ],
      ],
    );
  }
}
