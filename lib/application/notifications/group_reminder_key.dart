/// Identifies a grouped reminder: the one of a group, or the one of every
/// group, which gathers the cards when the groups are mixed or a moment is
/// beyond the auto grouping threshold.
class GroupReminderKey {
  const GroupReminderKey(int this.groupId);

  const GroupReminderKey.all() : groupId = null;

  /// `null` for the reminder of every group.
  final int? groupId;

  bool get isAll => groupId == null;

  @override
  bool operator ==(Object other) =>
      other is GroupReminderKey && other.groupId == groupId;

  @override
  int get hashCode => groupId.hashCode;
}
