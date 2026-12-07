import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/widgets/notice_banner.dart';
import '../../application/notifications/guard_providers.dart';
import '../../domain/notifications/reminder_settings.dart';
import '../../l10n/generated/app_localizations.dart';

/// Says when the reminder time of [reminders] falls in the quiet hours, whose
/// notifications arrive at their end instead. Nothing shows otherwise. It
/// carries its own top margin.
class QuietHoursNotice extends ConsumerWidget {
  const QuietHoursNotice(this.reminders, {super.key});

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
      padding: const EdgeInsets.only(top: 10),
      child: NoticeBanner(
        icon: Icons.do_not_disturb_on_outlined,
        message: message,
      ),
    );
  }
}
