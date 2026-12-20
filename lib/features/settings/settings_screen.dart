import 'package:flutter/foundation.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/alambic_colors.dart';
import '../../app/widgets/panel_row.dart';
import '../../app/widgets/section_label.dart';
import '../../app/widgets/settings_group.dart';
import '../../application/about/about_providers.dart';
import '../../application/preferences/interface_settings_providers.dart';
import '../../application/whats_new/whats_new_providers.dart';
import '../../data/about/app_links.dart';
import '../../l10n/generated/app_localizations.dart';
import '../review_schedules/review_schedules_screen.dart';
import '../whats_new/whats_new_sheet.dart';
import 'backup_screen.dart';
import 'contact_sheet.dart';
import 'display_settings_screen.dart';
import 'notification_settings_screen.dart';
import 'open_settings_screen.dart';

/// Settings tab: one row per category of settings, each opening its own
/// screen, then the "Feedback" and "About" links and, in debug builds, the
/// development tools.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);
    final installedNotes = ref.watch(installedReleaseNotesProvider).value;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 96),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 0, 4, 20),
          child: Text(
            strings.settingsTitle,
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700),
          ),
        ),
        SettingsGroup(
          children: [
            _category(
              context,
              Icons.notifications_outlined,
              strings.settingsNotifications,
              const NotificationSettingsScreen(),
            ),
            _category(
              context,
              Icons.tune,
              strings.settingsReviewSchedules,
              const ReviewSchedulesScreen(),
            ),
            _category(
              context,
              Icons.palette_outlined,
              strings.settingsDisplay,
              const DisplaySettingsScreen(),
            ),
            _category(
              context,
              Icons.settings_backup_restore,
              strings.settingsBackup,
              const BackupScreen(),
            ),
          ],
        ),
        const SizedBox(height: 24),
        SectionLabel(strings.settingsFeedbackSection),
        SettingsGroup(
          children: [
            PanelRow(
              icon: Icons.mail_outline,
              title: strings.settingsContact,
              onTap: () => showContactSheet(context),
            ),
            _link(
              ref,
              Icons.star_outline,
              strings.settingsRate,
              AppLinks.playStore,
            ),
            _link(
              ref,
              Icons.local_cafe_outlined,
              strings.settingsKofi,
              AppLinks.kofi,
            ),
          ],
        ),
        const SizedBox(height: 24),
        SectionLabel(strings.settingsAboutSection),
        SettingsGroup(
          children: [
            if (installedNotes != null)
              PanelRow(
                icon: Icons.auto_awesome_outlined,
                title: strings.settingsWhatsNew,
                onTap: () => showWhatsNewSheet(context, installedNotes),
              ),
            _link(
              ref,
              FontAwesomeIcons.github.data,
              strings.settingsGithub,
              AppLinks.repository,
            ),
            _link(
              ref,
              Icons.privacy_tip_outlined,
              strings.settingsPrivacyPolicy,
              AppLinks.privacyPolicy,
            ),
            PanelRow(
              icon: Icons.description_outlined,
              title: strings.settingsLicenses,
              onTap: () => showLicensePage(
                context: context,
                applicationName: 'Alambic',
                applicationVersion: ref.read(appVersionProvider).value,
              ),
            ),
          ],
        ),
        if (kDebugMode) ...[
          const SizedBox(height: 24),
          SectionLabel(strings.settingsDevelopmentSection),
          SettingsGroup(
            children: [
              PanelRow(
                icon: Icons.smartphone_outlined,
                title: strings.settingsReplayOnboarding,
                showsChevron: false,
                onTap: () => ref
                    .read(interfaceSettingsProvider.notifier)
                    .replayOnboarding(),
              ),
              PanelRow(
                icon: Icons.auto_awesome_outlined,
                title: strings.settingsReplayWhatsNew,
                subtitle: strings.settingsReplayWhatsNewHint,
                showsChevron: false,
                onTap: () => ref
                    .read(interfaceSettingsProvider.notifier)
                    .replayWhatsNew(),
              ),
            ],
          ),
        ],
        const SizedBox(height: 24),
        const _Version(),
      ],
    );
  }

  Widget _category(
    BuildContext context,
    IconData icon,
    String title,
    Widget screen,
  ) => PanelRow(
    icon: icon,
    title: title,
    onTap: () => openSettingsScreen(context, screen),
  );

  /// A row that opens [link] outside the app.
  Widget _link(WidgetRef ref, IconData icon, String title, Uri link) =>
      PanelRow(
        icon: icon,
        title: title,
        trailing: const Icon(Icons.open_in_new),
        onTap: () => ref.read(appAboutProvider).open(link),
      );
}

/// "Alambic v1.0.0", at the foot of the tab.
class _Version extends ConsumerWidget {
  const _Version();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final version = ref.watch(appVersionProvider).value;
    if (version == null) {
      return const SizedBox.shrink();
    }
    return Text(
      AppLocalizations.of(context).settingsVersion(version),
      textAlign: TextAlign.center,
      style: TextStyle(
        fontSize: 13,
        color: AlambicColors.of(context).textSecondary,
      ),
    );
  }
}
