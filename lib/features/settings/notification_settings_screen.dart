import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/formatting/date_labels.dart';
import '../../app/formatting/notification_time_settings_labels.dart';
import '../../app/theme/alambic_colors.dart';
import '../../app/widgets/panel_row.dart';
import '../../app/widgets/section_label.dart';
import '../../app/widgets/settings_group.dart';
import '../../application/distillation/distillation_providers.dart';
import '../../application/notifications/guard_providers.dart';
import '../../application/notifications/notification_presenter.dart';
import '../../application/notifications/notification_providers.dart';
import '../../l10n/generated/app_localizations.dart';
import '../pauses/global_pause_dialog.dart';
import 'choice_dialog.dart';
import 'exact_alarms_row.dart';
import 'notification_mode_screen.dart';
import 'notifications_permission_row.dart';
import 'open_settings_screen.dart';
import 'notification_time_screen.dart';
import 'settings_page.dart';

/// Everything that decides when and how the app notifies: the notification time, the
/// notification mode, the swipe reminder and the global pause of the
/// distillations, then under
/// "Permissions" the notifications themselves, the exact alarms and a test
/// notification.
class NotificationSettingsScreen extends StatelessWidget {
  const NotificationSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) => SettingsPage(
    title: AppLocalizations.of(context).settingsNotifications,
    children: const [_NotificationsPanel()],
  );
}

class _NotificationsPanel extends ConsumerWidget {
  const _NotificationsPanel();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);
    final timeSettings = ref.watch(notificationTimeSettingsProvider).value;
    final swipeReminder = ref.watch(swipeReminderDelayProvider);
    final pausedAt = ref.watch(globalPauseProvider).value;
    final notificationsKnown =
        ref.watch(notificationsAllowedProvider).value != null;
    final exactAlarmsKnown =
        ref.watch(exactAlarmsAllowedProvider).value != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SettingsGroup(
          children: [
            PanelRow(
              title: strings.notificationTimeTitle,
              value: timeSettings == null
                  ? null
                  : strings.notificationTimeLabel(timeSettings),
              onTap: () =>
                  openSettingsScreen(context, const NotificationTimeScreen()),
            ),
            PanelRow(
              title: strings.notificationModeTitle,
              value: timeSettings == null
                  ? null
                  : strings.notificationModeLabel(timeSettings),
              onTap: () =>
                  openSettingsScreen(context, const NotificationModeScreen()),
            ),
            PanelRow(
              title: strings.swipeReminderTitle,
              subtitle: strings.swipeReminderHint,
              value: swipeReminder.hasValue
                  ? strings.swipeReminderLabel(swipeReminder.value)
                  : null,
              onTap: () =>
                  _pickSwipeReminder(context, ref, swipeReminder.value),
            ),
            PanelRow(
              title: strings.pauseGlobal,
              subtitle: pausedAt == null
                  ? strings.pauseGlobalHint
                  : strings.pausedSince(strings.shortDate(pausedAt)),
              trailing: Switch(
                value: pausedAt != null,
                onChanged: (paused) => paused
                    ? confirmGlobalPause(context, ref)
                    : ref.read(distillationServiceProvider).resumeAll(),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        SectionLabel(strings.settingsPermissionsSection),
        SettingsGroup(
          children: [
            if (notificationsKnown) const NotificationsPermissionRow(),
            if (exactAlarmsKnown) const ExactAlarmsRow(),
            PanelRow(
              title: strings.testNotification,
              subtitle: strings.settingsTestNotificationHint,
              trailing: Icon(
                Icons.notifications_active_outlined,
                color: AlambicColors.of(context).textSecondary,
              ),
              onTap: () => ref.read(notificationPresenterProvider).sendTest(),
            ),
          ],
        ),
      ],
    );
  }

  /// Delays offered for the swipe reminder, in minutes; `0` turns it off.
  static const _swipeReminderMinutes = [0, 15, 30, 60, 120, 240];

  Future<void> _pickSwipeReminder(
    BuildContext context,
    WidgetRef ref,
    Duration? current,
  ) async {
    final strings = AppLocalizations.of(context);
    final choice = await showChoiceDialog(
      context,
      title: strings.swipeReminderTitle,
      options: {
        for (final minutes in _swipeReminderMinutes)
          minutes: strings.swipeReminderLabel(
            minutes == 0 ? null : Duration(minutes: minutes),
          ),
      },
      selected: current?.inMinutes ?? 0,
    );
    if (choice != null) {
      await ref
          .read(notificationSettingsServiceProvider)
          .setSwipeReminderDelay(
            choice == 0 ? null : Duration(minutes: choice),
          );
    }
  }
}
