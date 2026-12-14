import 'package:material_ui/material_ui.dart';

import '../../app/theme/alambic_colors.dart';
import '../../domain/whats_new/release_notes.dart';
import '../../l10n/generated/app_localizations.dart';

/// Share of the screen height a "What's new" sheet takes at most; longer
/// notes scroll.
const double _maxHeightShare = 0.6;

/// Bottom sheet listing the points of [notes] in the language of the app,
/// under the version. Completes when it is closed, by its
/// button, a swipe down or a touch outside.
Future<void> showWhatsNewSheet(BuildContext context, ReleaseNotes notes) =>
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * _maxHeightShare,
      ),
      builder: (context) => _WhatsNewSheet(notes),
    );

class _WhatsNewSheet extends StatelessWidget {
  const _WhatsNewSheet(this.notes);

  final ReleaseNotes notes;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final points = notes.pointsIn(Localizations.localeOf(context).languageCode);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              strings.whatsNewTitle(notes.version),
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [for (final point in points) _Point(point)],
              ),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(strings.whatsNewDismiss),
            ),
          ],
        ),
      ),
    );
  }
}

class _Point extends StatelessWidget {
  const _Point(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 8, right: 12),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: AlambicColors.of(context).accent,
              shape: BoxShape.circle,
            ),
            child: const SizedBox.square(dimension: 6),
          ),
        ),
        Expanded(
          child: Text(text, style: Theme.of(context).textTheme.bodyLarge),
        ),
      ],
    ),
  );
}
