import '../presets/preset.dart';
import '../presets/preset_interval.dart';
import 'after_last_step.dart';
import 'remanence_interval.dart';

/// How a group ends the sequence of its preset. It belongs to the group, not
/// to the preset, so that two groups can share a rhythm and end it
/// differently.
class SequenceEnd {
  const SequenceEnd({
    required this.afterLastStep,
    required this.remanenceInterval,
  });

  /// Learned after the last step: the end of a new group. Its remanence
  /// interval, 6 months, is the one offered when remanence is chosen.
  static const SequenceEnd standard = SequenceEnd(
    afterLastStep: AfterLastStep.acquired,
    remanenceInterval: RemanenceInterval.sixMonths,
  );

  final AfterLastStep afterLastStep;
  final RemanenceInterval remanenceInterval;

  /// Interval waited in remanence after the sequence of [preset]: the
  /// interval of the group, or the last step when it is longer, so that a
  /// short preset does not come back more often in remanence than in its
  /// sequence.
  PresetInterval remanenceAfter(Preset preset) {
    final groupInterval = remanenceInterval.interval;
    final lastStep = preset.intervals.last;
    return lastStep.length > groupInterval.length ? lastStep : groupInterval;
  }

  @override
  bool operator ==(Object other) =>
      other is SequenceEnd &&
      other.afterLastStep == afterLastStep &&
      other.remanenceInterval == remanenceInterval;

  @override
  int get hashCode => Object.hash(afterLastStep, remanenceInterval);
}
