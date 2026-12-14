import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Whether the Groups tab points out "New" once the tabs show: `true` right
/// after an onboarding gone through to its end, `false` when it was skipped,
/// and once "New" was pointed out.
class NewGroupTourController extends Notifier<bool> {
  @override
  bool build() => false;

  void request() => state = true;

  /// Whether to point out "New", forgotten so that it shows only once.
  bool take() {
    final requested = state;
    state = false;
    return requested;
  }
}
