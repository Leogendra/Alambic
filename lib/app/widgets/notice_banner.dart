import 'package:material_ui/material_ui.dart';

import '../theme/alambic_colors.dart';

/// A short [message] the user should not miss, in the warning colours of the
/// palette, with an [icon] in front.
class NoticeBanner extends StatelessWidget {
  const NoticeBanner({required this.icon, required this.message, super.key});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = AlambicColors.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: colors.againBackground,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          Icon(icon, size: 20, color: colors.againForeground),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                fontSize: 14,
                height: 1.4,
                color: colors.againForeground,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
