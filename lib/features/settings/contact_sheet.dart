import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../../application/about/about_providers.dart';
import '../../data/about/app_links.dart';
import '../../l10n/generated/app_localizations.dart';

/// Bottom sheet of "Contact us": what users can write about, then a mail or
/// a GitHub issue to write it in. Either button closes the sheet.
Future<void> showContactSheet(BuildContext context) =>
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => const _ContactSheet(),
    );

class _ContactSheet extends ConsumerWidget {
  const _ContactSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(strings.settingsContact, style: textTheme.titleLarge),
            const SizedBox(height: 12),
            Text(strings.contactIntro, style: textTheme.bodyLarge),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () => _sendEmail(context, ref),
              icon: const Icon(Icons.mail_outline),
              label: Text(strings.contactEmail),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () => _openIssue(context, ref),
              icon: Icon(FontAwesomeIcons.github.data),
              label: Text(strings.contactGithub),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  /// Opens the mail app on the contact address. On a phone without one, the
  /// address is copied instead, and a snackbar says so.
  Future<void> _sendEmail(BuildContext context, WidgetRef ref) async {
    final strings = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final about = ref.read(appAboutProvider);
    final version = await ref.read(appVersionProvider.future);
    if (context.mounted) {
      Navigator.of(context).pop();
    }
    if (await about.open(AppLinks.contactEmail(version))) {
      return;
    }
    await Clipboard.setData(const ClipboardData(text: AppLinks.contactAddress));
    messenger.showSnackBar(
      SnackBar(
        content: Text(strings.contactNoEmailApp(AppLinks.contactAddress)),
      ),
    );
  }

  Future<void> _openIssue(BuildContext context, WidgetRef ref) async {
    final about = ref.read(appAboutProvider);
    Navigator.of(context).pop();
    await about.open(AppLinks.newIssue);
  }
}
