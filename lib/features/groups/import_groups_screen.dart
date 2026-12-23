import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/layout/bottom_action_area.dart';
import '../../app/theme/alambic_colors.dart';
import '../../app/widgets/surface_panel.dart';
import '../../app/widgets/text_input_dialog.dart';
import '../../application/groups/chosen_group.dart';
import '../../application/groups/group_file_providers.dart';
import '../../l10n/generated/app_localizations.dart';

/// "Import groups", for a file that holds several: which ones to create, all
/// of them at first, and under which names. Pops with the chosen groups, or
/// with `null` when the user goes back.
class ImportGroupsScreen extends ConsumerStatefulWidget {
  const ImportGroupsScreen({required this.proposals, super.key});

  /// Every group of the file, under a free name.
  final List<ChosenGroup> proposals;

  @override
  ConsumerState<ImportGroupsScreen> createState() => _ImportGroupsScreenState();
}

class _ImportGroupsScreenState extends ConsumerState<ImportGroupsScreen> {
  late final List<ChosenGroup> _groups = [...widget.proposals];

  /// The rows that can be ticked: a group whose cards are all skipped is shown
  /// so that the user knows what became of it.
  late final Set<int> _importable = {
    for (final (index, (:group, name: _)) in _groups.indexed)
      if (group.cards.isNotEmpty) index,
  };
  late final Set<int> _ticked = {..._importable};

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(strings.groupImportTitle)),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    strings.groupImportNote,
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.4,
                      color: AlambicColors.of(context).textSecondary,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                SurfacePanel(
                  padding: const EdgeInsets.only(left: 4, right: 8),
                  children: [
                    _selectAll(strings),
                    for (var index = 0; index < _groups.length; index++)
                      _row(strings, index),
                  ],
                ),
              ],
            ),
          ),
          BottomActionArea(
            child: FilledButton(
              onPressed: _ticked.isEmpty ? null : _import,
              child: Text(strings.groupImportButton(_ticked.length)),
            ),
          ),
        ],
      ),
    );
  }

  /// Ticks every group, or none once they all are.
  Widget _selectAll(AppLocalizations strings) {
    final isAll = _ticked.length == _importable.length;
    return _TickRow(
      title: strings.groupImportSelectAll,
      value: isAll ? true : (_ticked.isEmpty ? false : null),
      onTap: () => setState(() {
        _ticked.clear();
        if (!isAll) {
          _ticked.addAll(_importable);
        }
      }),
    );
  }

  Widget _row(AppLocalizations strings, int index) {
    final (:group, :name) = _groups[index];
    final cards = strings.cardCount(group.cards.length);
    final isImportable = _importable.contains(index);
    return _TickRow(
      title: name,
      subtitle: group.skippedCards == 0
          ? cards
          : strings.groupImportSkipped(cards, group.skippedCards),
      value: _ticked.contains(index),
      onTap: isImportable
          ? () => setState(() {
              if (!_ticked.remove(index)) {
                _ticked.add(index);
              }
            })
          : null,
      trailing: isImportable
          ? IconButton(
              tooltip: strings.groupImportRename,
              icon: const Icon(Icons.edit_outlined, size: 20),
              color: AlambicColors.of(context).textSecondary,
              onPressed: () => _rename(strings, index),
            )
          : null,
    );
  }

  /// A name already used gets the first free number.
  Future<void> _rename(AppLocalizations strings, int index) async {
    final (:group, :name) = _groups[index];
    final typed = await showTextInputDialog(
      context,
      title: strings.groupImportRename,
      label: strings.groupNameLabel,
      initialText: name,
    );
    if (typed == null || typed == name || !mounted) {
      return;
    }
    final free = await ref
        .read(groupImportServiceProvider)
        .freeName(
          typed,
          reserved: {
            for (final (other, (group: _, :name)) in _groups.indexed)
              if (other != index) name,
          },
        );
    if (mounted) {
      setState(() => _groups[index] = (group: group, name: free));
    }
  }

  void _import() => Navigator.of(context).pop<List<ChosenGroup>>([
    for (final (index, group) in _groups.indexed)
      if (_ticked.contains(index)) group,
  ]);
}

/// A row with a checkbox at its start. It cannot be ticked without [onTap].
class _TickRow extends StatelessWidget {
  const _TickRow({
    required this.title,
    required this.value,
    required this.onTap,
    this.subtitle,
    this.trailing,
  });

  final String title;
  final String? subtitle;

  /// `null` when only a part of what the row stands for is ticked.
  final bool? value;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final colors = AlambicColors.of(context);
    return Row(
      children: [
        Expanded(
          child: MergeSemantics(
            child: InkWell(
              onTap: onTap,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 60),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [
                      Checkbox(
                        value: value,
                        tristate: true,
                        onChanged: onTap == null ? null : (_) => onTap!(),
                      ),
                      const SizedBox(width: 4),
                      Expanded(child: _texts(colors)),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        ?trailing,
      ],
    );
  }

  Widget _texts(AlambicColors colors) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 2,
    children: [
      Text(
        title,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: onTap == null ? colors.textSecondary : colors.textPrimary,
        ),
      ),
      if (subtitle case final subtitle?)
        Text(
          subtitle,
          style: TextStyle(fontSize: 13, color: colors.textSecondary),
        ),
    ],
  );
}
