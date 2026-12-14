import 'group_reminder_key.dart';

/// Content of a grouped reminder: "Capitals: 5 cards to review", or "12
/// cards to review" with "Capitals (2), Spanish (5)" for the reminder of
/// every group.
class GroupReminder {
  const GroupReminder({
    required this.key,
    required this.groups,
    required this.alert,
  });

  /// Gathers the waiting cards of the groups [groupIds], one entry per card.
  factory GroupReminder.of(
    GroupReminderKey key,
    Iterable<int> groupIds,
    Map<int, String> groupNames, {
    required bool alert,
  }) {
    final counts = <int, int>{};
    for (final groupId in groupIds) {
      counts.update(groupId, (count) => count + 1, ifAbsent: () => 1);
    }
    return GroupReminder(
      key: key,
      groups: [
        for (final MapEntry(key: groupId, value: count) in counts.entries)
          (name: groupNames[groupId] ?? '', count: count),
      ],
      alert: alert,
    );
  }

  final GroupReminderKey key;

  /// Groups of the waiting cards with their number of cards, in the order
  /// they come: the group of the reminder alone, unless it is the reminder
  /// of every group.
  final List<({String name, int count})> groups;

  /// Rings and vibrates; `false` when only the count of a reminder already
  /// shown is refreshed.
  final bool alert;

  /// Due cards waiting in the reminder.
  int get count => groups.fold(0, (sum, group) => sum + group.count);
}
