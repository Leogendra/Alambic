import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/alambic_colors.dart';
import '../../app/widgets/busy_dialog.dart';
import '../../app/widgets/spotlight_route.dart';
import '../../app/widgets/surface_panel.dart';
import '../../app/widgets/text_input_dialog.dart';
import '../../application/cards/card_providers.dart';
import '../../application/groups/chosen_group.dart';
import '../../application/groups/group_file_providers.dart';
import '../../application/groups/group_import_report.dart';
import '../../application/groups/group_providers.dart';
import '../../application/onboarding/onboarding_providers.dart';
import '../../data/group_file/invalid_group_file_exception.dart';
import '../../data/group_file/invalid_group_file_kind.dart';
import '../../data/group_import/csv/csv_source.dart';
import '../../data/group_import/import_source.dart';
import '../../data/group_import/imported_group.dart';
import '../../l10n/generated/app_localizations.dart';
import '../cards/card_list_tile.dart';
import '../cards/card_navigation.dart';
import '../cards/card_status_formatter_provider.dart';
import 'group_detail_screen.dart';
import 'group_summary_tile.dart';
import 'import_csv_screen.dart';
import 'import_from_dialog.dart';
import 'import_groups_screen.dart';
import 'new_group_dialog.dart';
import 'ready_groups_screen.dart';

/// Groups tab: card search on top, then the groups. Right after the
/// onboarding, "New" is pointed out.
class GroupsScreen extends ConsumerStatefulWidget {
  const GroupsScreen({super.key});

  @override
  ConsumerState<GroupsScreen> createState() => _GroupsScreenState();
}

class _GroupsScreenState extends ConsumerState<GroupsScreen> {
  String _query = '';
  final TextEditingController _searchController = TextEditingController();
  final GlobalKey _newButton = GlobalKey();
  final GlobalKey _newContent = GlobalKey();

  @override
  void initState() {
    super.initState();
    if (ref.read(newGroupTourProvider)) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _pointOutNew());
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  /// Dims the tab but "New"; touching it goes on as "New" does.
  Future<void> _pointOutNew() async {
    if (!mounted || !ref.read(newGroupTourProvider.notifier).take()) {
      return;
    }
    final touched = await showSpotlight(
      context,
      target: _newButton,
      frame: _newContent,
      message: AppLocalizations.of(context).groupsNewTour,
    );
    if (touched && mounted) {
      await _createGroup();
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 96),
      children: [
        _header(strings),
        const SizedBox(height: 16),
        _searchField(strings),
        const SizedBox(height: 16),
        if (_query.isEmpty) _groupList(strings) else _searchResults(strings),
      ],
    );
  }

  /// The "x" at the right end clears the text, and only shows once there is
  /// some; the field keeps its focus.
  Widget _searchField(AppLocalizations strings) => TextField(
    controller: _searchController,
    decoration: InputDecoration(
      hintText: strings.groupsSearchHint,
      prefixIcon: const Icon(Icons.search),
      suffixIcon: _searchController.text.isEmpty
          ? null
          : IconButton(
              tooltip: strings.commonClear,
              icon: const Icon(Icons.close),
              onPressed: _clearSearch,
            ),
    ),
    onChanged: (text) => setState(() => _query = text.trim()),
  );

  void _clearSearch() {
    _searchController.clear();
    setState(() => _query = '');
  }

  Widget _header(AppLocalizations strings) => Text(
    strings.groupsTitle,
    style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700),
  );

  /// One row per group, in a single panel, then "New" under the last one.
  Widget _groupList(AppLocalizations strings) {
    final summaries = ref.watch(groupSummariesProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (summaries.isNotEmpty)
          SurfacePanel(
            children: [
              for (final summary in summaries)
                GroupSummaryTile(
                  summary: summary,
                  onTap: () => _openGroup(summary.groupId),
                ),
            ],
          ),
        const SizedBox(height: 8),
        TextButton(
          key: _newButton,
          onPressed: _createGroup,
          child: Row(
            key: _newContent,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.add, size: 18),
              const SizedBox(width: 8),
              Text(strings.commonNew),
            ],
          ),
        ),
      ],
    );
  }

  Widget _searchResults(AppLocalizations strings) {
    final results = ref.watch(cardSearchProvider(_query));
    final formatter = watchCardStatusFormatter(context, ref);
    if (results == null || formatter == null) {
      return const SizedBox.shrink();
    } else if (results.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          strings.groupsNoResult,
          textAlign: TextAlign.center,
          style: TextStyle(color: AlambicColors.of(context).textSecondary),
        ),
      );
    } else {
      return SurfacePanel(
        children: [
          for (final card in results)
            CardListTile(
              card: card,
              formatter: formatter,
              onTap: () => openCard(context, card.id),
            ),
        ],
      );
    }
  }

  void _openGroup(int groupId) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (context) => GroupDetailScreen(groupId: groupId),
    ),
  );

  Future<void> _createGroup() async {
    final choice = await showNewGroupDialog(context);
    if (!mounted) {
      return;
    }
    switch (choice) {
      case null:
        return;
      case NewGroupChoice.empty:
        await _createEmptyGroup();
      case NewGroupChoice.readyGroup:
        await Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (context) => const ReadyGroupsScreen(),
          ),
        );
      case NewGroupChoice.import:
        if (await showImportFromDialog(context) && mounted) {
          await _importGroups();
        }
    }
  }

  Future<void> _createEmptyGroup() async {
    final strings = AppLocalizations.of(context);
    final name = await showTextInputDialog(
      context,
      title: strings.newGroupTitle,
      label: strings.groupNameLabel,
    );
    if (name != null) {
      await ref.read(groupServiceProvider).create(name);
    }
  }

  /// Reads a file, lets the user choose among its groups when it has several,
  /// or the columns of a CSV file, and creates them. A single group is opened.
  /// A refused file creates nothing.
  Future<void> _importGroups() async {
    final strings = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final service = ref.read(groupImportServiceProvider);
    ImportSource? source;
    try {
      source = await whileBusy(context, service.pick);
      if (source == null || !mounted) {
        return;
      }
      final chosen = await _chooseGroups(source);
      if (chosen == null || !mounted) {
        return;
      }
      final picked = source;
      final report = await whileBusy(
        context,
        () => service.import(picked, chosen),
      );
      if (source.groups.length > 1 || report.skippedCards > 0) {
        messenger.showSnackBar(
          SnackBar(content: Text(_reportMessage(strings, report))),
        );
      }
      if (source.groups.length == 1 && mounted) {
        _openGroup(report.groupIds.single);
      }
    } on InvalidGroupFileException catch (error) {
      messenger.showSnackBar(
        SnackBar(content: Text(_fileMessage(strings, error.kind))),
      );
    } on Exception {
      messenger.showSnackBar(SnackBar(content: Text(strings.groupFileFailed)));
    } finally {
      await source?.close();
    }
  }

  /// The groups of [source] to create, under free names. `null` when
  /// cancelled.
  Future<List<ChosenGroup>?> _chooseGroups(ImportSource source) async {
    if (source is CsvSource) {
      final group = await Navigator.of(context).push(
        MaterialPageRoute<ImportedGroup>(
          builder: (context) => ImportCsvScreen(source: source),
        ),
      );
      return group == null || !mounted ? null : _nameSingle(group);
    } else if (source.groups.length == 1) {
      return _nameSingle(source.groups.single);
    }
    final proposals = await ref
        .read(groupImportServiceProvider)
        .proposals(source);
    if (!mounted) {
      return null;
    }
    return Navigator.of(context).push(
      MaterialPageRoute<List<ChosenGroup>>(
        builder: (context) => ImportGroupsScreen(proposals: proposals),
      ),
    );
  }

  Future<List<ChosenGroup>?> _nameSingle(ImportedGroup group) async {
    final name = await _chooseName(group.name);
    return name == null ? null : [(group: group, name: name)];
  }

  /// [fileName] when it is free; else asks, starting from the first free
  /// "name (1)", until the name is free. `null` when cancelled.
  Future<String?> _chooseName(String fileName) async {
    final strings = AppLocalizations.of(context);
    final service = ref.read(groupImportServiceProvider);
    var name = fileName;
    while (await service.isNameTaken(name)) {
      if (!mounted) {
        return null;
      }
      final suggestion = await service.freeName(fileName);
      if (!mounted) {
        return null;
      }
      final chosen = await showTextInputDialog(
        context,
        title: strings.groupImportNameTakenTitle,
        label: strings.groupNameLabel,
        initialText: suggestion,
      );
      if (chosen == null) {
        return null;
      }
      name = chosen;
    }
    return name;
  }

  String _reportMessage(AppLocalizations strings, GroupImportReport report) {
    final groups = strings.groupImportDone(report.groupIds.length);
    return report.skippedCards == 0
        ? groups
        : strings.groupImportDoneSkipped(groups, report.skippedCards);
  }

  String _fileMessage(AppLocalizations strings, InvalidGroupFileKind kind) =>
      switch (kind) {
        InvalidGroupFileKind.notAGroupFile => strings.groupFileNotAGroup,
        InvalidGroupFileKind.incompatibleVersion =>
          strings.groupFileIncompatibleVersion,
        InvalidGroupFileKind.corrupted => strings.groupFileCorrupted,
        InvalidGroupFileKind.tooLarge => strings.groupFileTooLarge,
        InvalidGroupFileKind.noCard => strings.groupFileNoCard,
      };
}
