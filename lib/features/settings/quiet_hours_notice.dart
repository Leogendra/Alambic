import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/widgets/notice_banner.dart';
import '../../application/notifications/guard_providers.dart';
import '../../domain/notifications/notification_time_settings.dart';
import '../../l10n/generated/app_localizations.dart';

/// Says when the notification time of [timeSettings] falls in the quiet hours, whose
/// notifications arrive at their end instead. Nothing shows otherwise. It
/// carries its own top margin.
class QuietHoursNotice extends ConsumerWidget {
  const QuietHoursNotice(this.timeSettings, {super.key});

  final NotificationTimeSettings timeSettings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final guards = ref.watch(notificationGuardsProvider).value;
    if (guards == null) {
      return const SizedBox.shrink();
    }
    final strings = AppLocalizations.of(context);
    final end = guards.quietEnd.toString();
    final String? message;
    if (timeSettings.spreadsOverRange) {
      message =
          guards.overlapsQuiet(timeSettings.rangeStart, timeSettings.rangeEnd)
          ? strings.notificationTimeQuietRange(end)
          : null;
    } else {
      message = guards.isQuiet(timeSettings.dailySlot)
          ? strings.notificationTimeQuietFixed(
              timeSettings.dailySlot.toString(),
              end,
            )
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
