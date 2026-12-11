import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'new_group_tour_controller.dart';

final newGroupTourProvider = NotifierProvider<NewGroupTourController, bool>(
  NewGroupTourController.new,
);
