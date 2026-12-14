import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/formatting/clock_time_conversions.dart';
import '../../app/theme/alambic_colors.dart';
import '../../app/widgets/panel_row.dart';
import '../../app/widgets/segment_option.dart';
import '../../app/widgets/segmented_choice.dart';
import '../../app/widgets/settings_group.dart';
import '../../application/notifications/guard_providers.dart';
import '../../domain/notifications/notification_guards.dart';
import '../../domain/notifications/notification_time_kind.dart';
import '../../domain/notifications/notification_time_settings.dart';
import '../../domain/scheduling/clock_time.dart';
import '../../l10n/generated/app_localizations.dart';
import 'quiet_hours_notice.dart';

/// "Horaire": a fixed time or a time range, for every group, then the quiet
/// hours. Each change is saved at once, except a range whose end would precede
/// its start: it is refused with a message.
class NotificationTimeScreen extends ConsumerWidget {
  const NotificationTimeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);
    final colors = AlambicColors.of(context);
    final timeSettings = ref.watch(notificationTimeSettingsProvider).value;
    return Scaffold(
      appBar: AppBar(title: Text(strings.notificationTimeTitle)),
      body: timeSettings == null
          ? const SizedBox.shrink()
          : SafeArea(
              top: false,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                children: [
                  SegmentedChoice<NotificationTimeKind>(
                    options: [
                      SegmentOption(
                        NotificationTimeKind.fixedTime,
                        strings.notificationTimeFixed,
                      ),
                      SegmentOption(
                        NotificationTimeKind.timeRange,
                        strings.notificationTimeRange,
                      ),
                    ],
                    selected: timeSettings.scheduleKind,
                    onSelected: (kind) =>
                        _save(ref, timeSettings.copyWith(scheduleKind: kind)),
                  ),
                  const SizedBox(height: 14),
                  SettingsGroup(
                    children: _timeRows(context, ref, timeSettings),
                  ),
                  QuietHoursNotice(timeSettings),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(4, 10, 4, 0),
                    child: Text(
                      switch (timeSettings.scheduleKind) {
                        NotificationTimeKind.fixedTime =>
                          strings.notificationTimeHint,
                        NotificationTimeKind.timeRange =>
                          '${strings.notificationTimeRangeHint} ${strings.notificationTimeHint}',
                      },
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.4,
                        color: colors.textSecondary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  const _QuietHoursSetting(),
                ],
              ),
            ),
    );
  }

  List<Widget> _timeRows(
    BuildContext context,
    WidgetRef ref,
    NotificationTimeSettings timeSettings,
  ) {
    final strings = AppLocalizations.of(context);
    return switch (timeSettings.scheduleKind) {
      NotificationTimeKind.fixedTime => [
        _timeRow(
          context,
          strings.notificationTimeFixedTime,
          timeSettings.fixedTime,
          (time) => _save(ref, timeSettings.copyWith(fixedTime: time)),
        ),
      ],
      NotificationTimeKind.timeRange => [
        _timeRow(
          context,
          strings.notificationTimeRangeStart,
          timeSettings.rangeStart,
          (time) =>
              _saveRange(context, ref, timeSettings.copyWith(rangeStart: time)),
        ),
        _timeRow(
          context,
          strings.notificationTimeRangeEnd,
          timeSettings.rangeEnd,
          (time) =>
              _saveRange(context, ref, timeSettings.copyWith(rangeEnd: time)),
        ),
      ],
    };
  }

  Future<void> _saveRange(
    BuildContext context,
    WidgetRef ref,
    NotificationTimeSettings timeSettings,
  ) async {
    if (timeSettings.hasOrderedRange) {
      await _save(ref, timeSettings);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context).notificationTimeRangeUnordered,
          ),
        ),
      );
    }
  }

  Future<void> _save(WidgetRef ref, NotificationTimeSettings timeSettings) =>
      ref
          .read(notificationSettingsServiceProvider)
          .saveNotificationTimeSettings(timeSettings);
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
