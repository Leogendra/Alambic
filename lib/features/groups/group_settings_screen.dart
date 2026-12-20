import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/alambic_colors.dart';
import '../../app/widgets/panel_row.dart';
import '../../app/widgets/segment_option.dart';
import '../../app/widgets/segmented_choice.dart';
import '../../app/widgets/surface_panel.dart';
import '../../app/widgets/text_input_dialog.dart';
import '../../application/groups/group_file_providers.dart';
import '../../application/groups/group_providers.dart';
import '../../domain/groups/asked_sides.dart';
import '../../domain/groups/card_group.dart';
import '../../l10n/generated/app_localizations.dart';

/// Name, asked side, typed answer and deletion of a group. The review schedule and what
/// comes after its last step are set from the "Distill" screen.
class GroupSettingsScreen extends ConsumerWidget {
  const GroupSettingsScreen({required this.groupId, super.key});

  final int groupId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);
    final group = ref.watch(groupProvider(groupId)).value;
    return Scaffold(
      appBar: AppBar(title: Text(strings.groupSettingsTitle)),
      body: group == null
          ? const SizedBox.shrink()
          : SafeArea(
              top: false,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                children: [
                  SurfacePanel(children: [_nameRow(context, ref, group)]),
                  const SizedBox(height: 24),
                  SurfacePanel(
                    children: [
                      _askedSidesRow(context, ref, group),
                      _typedAnswerRow(context, ref, group),
                    ],
                  ),
                  const SizedBox(height: 24),
                  SurfacePanel(
                    children: [
                      _saveRow(context, ref, group),
                      _shareRow(context, ref, group),
                    ],
                  ),
                  const SizedBox(height: 24),
                  SurfacePanel(children: [_deleteRow(context, ref, group)]),
                ],
              ),
            ),
    );
  }

  Widget _nameRow(BuildContext context, WidgetRef ref, CardGroup group) {
    final strings = AppLocalizations.of(context);
    return PanelRow(
      title: strings.groupNameLabel,
      value: group.name,
      onTap: () async {
        final name = await showTextInputDialog(
          context,
          title: strings.groupNameLabel,
          label: strings.groupNameLabel,
          initialText: group.name,
        );
        if (name != null) {
          await ref.read(groupServiceProvider).rename(group.id, name);
        }
      },
    );
  }

  Widget _typedAnswerRow(BuildContext context, WidgetRef ref, CardGroup group) {
    final strings = AppLocalizations.of(context);
    return PanelRow(
      title: strings.groupTypedAnswer,
      subtitle: strings.groupTypedAnswerHint,
      trailing: Switch(
        value: group.typedAnswer,
        onChanged: (enabled) => ref
            .read(groupServiceProvider)
            .setTypedAnswer(group.id, enabled: enabled),
      ),
    );
  }

  /// Title, then the choice at full width: three segments do not fit beside
  /// the title.
  Widget _askedSidesRow(BuildContext context, WidgetRef ref, CardGroup group) {
    final strings = AppLocalizations.of(context);
    final colors = AlambicColors.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          Text(
            strings.groupAskedSides,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: colors.textPrimary,
            ),
          ),
          SegmentedChoice<AskedSides>(
            options: [
              SegmentOption(AskedSides.front, strings.groupAskedFront),
              SegmentOption(AskedSides.back, strings.groupAskedBack),
              SegmentOption(AskedSides.random, strings.groupAskedRandom),
            ],
            selected: group.askedSides,
            onSelected: (askedSides) => ref
                .read(groupServiceProvider)
                .setAskedSides(group.id, askedSides),
          ),
          Text(
            strings.groupAskedSidesHint,
            style: TextStyle(
              fontSize: 13,
              height: 1.35,
              color: colors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _saveRow(BuildContext context, WidgetRef ref, CardGroup group) {
    final strings = AppLocalizations.of(context);
    return PanelRow(
      title: strings.groupExport,
      subtitle: strings.groupExportHint,
      trailing: const Icon(Icons.download_outlined),
      onTap: () => _export(context, () async {
        final saved = await ref.read(groupFileServiceProvider).save(group.id);
        if (saved && context.mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(strings.groupExported)));
        }
      }),
    );
  }

  Widget _shareRow(BuildContext context, WidgetRef ref, CardGroup group) {
    final strings = AppLocalizations.of(context);
    return PanelRow(
      title: strings.groupExportShare,
      subtitle: strings.groupExportShareHint,
      trailing: const Icon(Icons.ios_share),
      onTap: () => _export(
        context,
        () => ref.read(groupFileServiceProvider).share(group.id),
      ),
    );
  }

  /// Runs an export, telling the user when it fails.
  Future<void> _export(
    BuildContext context,
    Future<void> Function() action,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final failed = AppLocalizations.of(context).groupExportFailed;
    try {
      await action();
    } on Exception {
      messenger.showSnackBar(SnackBar(content: Text(failed)));
    }
  }

  Widget _deleteRow(BuildContext context, WidgetRef ref, CardGroup group) {
    final strings = AppLocalizations.of(context);
    final summary = ref.watch(groupSummaryProvider(group.id));
    return PanelRow(
      title: strings.groupDelete,
      titleColor: Theme.of(context).colorScheme.error,
      trailing: Icon(
        Icons.delete_outline,
        color: Theme.of(context).colorScheme.error,
      ),
      onTap: () async {
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(strings.groupDeleteConfirmTitle(group.name)),
            content: Text(
              strings.groupDeleteConfirmBody(summary?.cardCount ?? 0),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(strings.commonCancel),
              ),
              TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: Theme.of(context).colorScheme.error,
                ),
                onPressed: () => Navigator.of(context).pop(true),
                child: Text(strings.commonDelete),
              ),
            ],
          ),
        );
        if (confirmed == true && context.mounted) {
          await ref.read(groupServiceProvider).delete(group.id);
          if (context.mounted) {
            Navigator.of(context).popUntil((route) => route.isFirst);
          }
        }
      },
    );
  }
}
