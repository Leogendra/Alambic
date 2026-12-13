import 'package:material_ui/material_ui.dart';

import '../../app/widgets/choice_tile.dart';
import '../../l10n/generated/app_localizations.dart';

/// What "New" creates: an empty group, named afterwards, a sample group,
/// picked afterwards among the templates, or a group read from a file.
enum NewGroupChoice { empty, sample, import }

/// Asks what "New" creates: an empty group, a sample group from the
/// templates, or a group imported from a file. Returns `null` when the dialog
/// is dismissed.
Future<NewGroupChoice?> showNewGroupDialog(BuildContext context) =>
    showDialog<NewGroupChoice>(
      context: context,
      builder: (context) => const _NewGroupDialog(),
    );

class _NewGroupDialog extends StatelessWidget {
  const _NewGroupDialog();

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return SimpleDialog(
      title: Text(strings.newGroupTitle),
      contentPadding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      children: [
        ChoiceTile(
          label: strings.newGroupEmpty,
          detail: strings.newGroupEmptyHint,
          isSelected: false,
          onTap: () => Navigator.of(context).pop(NewGroupChoice.empty),
        ),
        const SizedBox(height: 8),
        ChoiceTile(
          label: strings.newGroupSample,
          detail: strings.newGroupSampleHint,
          isSelected: false,
          onTap: () => Navigator.of(context).pop(NewGroupChoice.sample),
        ),
        const SizedBox(height: 8),
        ChoiceTile(
          label: strings.newGroupImport,
          detail: strings.newGroupImportHint,
          isSelected: false,
          onTap: () => Navigator.of(context).pop(NewGroupChoice.import),
        ),
      ],
    );
  }
}
