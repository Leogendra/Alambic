import 'package:material_ui/material_ui.dart';

import '../../app/widgets/choice_tile.dart';
import '../../l10n/generated/app_localizations.dart';

/// Lists what can be imported, app by app. Returns whether the user goes on to
/// pick a file. The choice itself is not returned: the format is told by the
/// content of the file, so a file picked from the wrong line is imported all
/// the same.
Future<bool> showImportFromDialog(BuildContext context) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => const _ImportFromDialog(),
    ) ??
    false;

class _ImportFromDialog extends StatelessWidget {
  const _ImportFromDialog();

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return SimpleDialog(
      title: Text(strings.importFromTitle),
      contentPadding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      children: [
        _source(context, strings.appTitle, strings.importFromAlambicHint),
        const SizedBox(height: 8),
        _source(context, strings.importFromAnki, strings.importFromAnkiHint),
        const SizedBox(height: 8),
        _source(context, strings.importFromText, strings.importFromTextHint),
      ],
    );
  }

  Widget _source(BuildContext context, String label, String detail) =>
      ChoiceTile(
        label: label,
        detail: detail,
        isSelected: false,
        onTap: () => Navigator.of(context).pop(true),
      );
}
