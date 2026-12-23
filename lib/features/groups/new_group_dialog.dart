import 'package:material_ui/material_ui.dart';

import '../../app/widgets/choice_tile.dart';
import '../../l10n/generated/app_localizations.dart';

/// What "New" creates: an empty group, named afterwards, a ready-to-use group,
/// picked afterwards among the ready-to-use groups, or the groups read from a
/// file.
enum NewGroupChoice { empty, readyGroup, import }

/// Asks what "New" creates: an empty group, a ready-to-use group, or groups
/// imported from a file. Returns `null` when the dialog is dismissed.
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
          label: strings.newGroupReady,
          detail: strings.newGroupReadyHint,
          isSelected: false,
          onTap: () => Navigator.of(context).pop(NewGroupChoice.readyGroup),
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
