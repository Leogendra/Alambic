import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/widgets/choice_tile.dart';
import '../../app/widgets/count_stepper.dart';
import '../../app/widgets/panel_row.dart';
import '../../app/widgets/settings_group.dart';
import '../../application/notifications/guard_providers.dart';
import '../../domain/notifications/notification_guards.dart';
import '../../domain/notifications/notification_mode.dart';
import '../../domain/notifications/reminder_settings.dart';
import '../../l10n/generated/app_localizations.dart';

/// "Mode de notification": one notification per card, or one grouped reminder
/// per group whose cards can be chained, then whether the groups are mixed,
/// and the auto grouping, which only acts on the card notifications. Each
/// change is saved at once.
class NotificationModeScreen extends ConsumerWidget {
  const NotificationModeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);
    final reminders = ref.watch(reminderSettingsProvider).value;
    return Scaffold(
      appBar: AppBar(title: Text(strings.notificationModeTitle)),
      body: reminders == null
          ? const SizedBox.shrink()
          : SafeArea(
              top: false,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                children: [
                  ChoiceTile(
                    label: strings.notificationModePerCard,
                    detail: strings.notificationModePerCardHint,
                    isSelected:
                        reminders.notificationMode == NotificationMode.perCard,
                    onTap: () => _save(
                      ref,
                      reminders.copyWith(
                        notificationMode: NotificationMode.perCard,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  ChoiceTile(
                    label: strings.notificationModeGrouped,
                    detail: strings.notificationModeGroupedHint,
                    isSelected:
                        reminders.notificationMode == NotificationMode.grouped,
                    onTap: () => _save(
                      ref,
                      reminders.copyWith(
                        notificationMode: NotificationMode.grouped,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  SettingsGroup(
                    children: [
                      PanelRow(
                        title: strings.notificationMixGroups,
                        subtitle: strings.notificationMixGroupsHint,
                        trailing: Switch(
                          value: reminders.mixGroups,
                          onChanged: (mixed) =>
                              _save(ref, reminders.copyWith(mixGroups: mixed)),
                        ),
                      ),
                    ],
                  ),
                  if (reminders.notificationMode ==
                      NotificationMode.perCard) ...[
                    const SizedBox(height: 24),
                    const _AutoGroupSetting(),
                  ],
                ],
              ),
            ),
    );
  }

  Future<void> _save(WidgetRef ref, ReminderSettings reminders) => ref
      .read(notificationSettingsServiceProvider)
      .saveReminderSettings(reminders);
}

/// "Regroupement auto": beyond the threshold, the card notifications of a
/// moment are replaced by a single one.
class _AutoGroupSetting extends ConsumerWidget {
  const _AutoGroupSetting();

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
          title: strings.guardsAutoGroup,
          subtitle: strings.guardsAutoGroupHint,
          trailing: Switch(
            value: guards.autoGroupEnabled,
            onChanged: (enabled) =>
                save(guards.copyWith(autoGroupEnabled: enabled)),
          ),
        ),
        if (guards.autoGroupEnabled)
          PanelRow(
            title: strings.guardsAutoGroupThreshold,
            trailing: CountStepper(
              value: guards.autoGroupThreshold,
              label: '${guards.autoGroupThreshold}',
              decreaseTooltip: strings.guardsDecrease,
              increaseTooltip: strings.guardsIncrease,
              onChanged: (threshold) =>
                  save(guards.copyWith(autoGroupThreshold: threshold)),
            ),
          ),
      ],
    );
  }
}
