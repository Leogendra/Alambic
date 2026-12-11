import 'package:material_ui/material_ui.dart';

import '../theme/alambic_colors.dart';

/// Dims the whole screen but [target], a widget already laid out, and shows
/// [message] under it. Completes with `true` when [target] is touched, and
/// `false` when the user touches elsewhere or goes back.
Future<bool> showSpotlight(
  BuildContext context, {
  required GlobalKey target,
  required String message,
}) async {
  final box = target.currentContext?.findRenderObject() as RenderBox?;
  if (box == null || !box.hasSize) {
    return false;
  }
  final rect = box.localToGlobal(Offset.zero) & box.size;
  final touched = await Navigator.of(context).push<bool>(
    PageRouteBuilder<bool>(
      opaque: false,
      barrierDismissible: false,
      pageBuilder: (context, _, _) => Material(
        type: MaterialType.transparency,
        child: _Spotlight(hole: rect.inflate(6), message: message),
      ),
      transitionsBuilder: (context, animation, _, child) =>
          FadeTransition(opacity: animation, child: child),
    ),
  );
  return touched ?? false;
}

class _Spotlight extends StatelessWidget {
  const _Spotlight({required this.hole, required this.message});

  final Rect hole;
  final String message;

  static const Radius _radius = Radius.circular(14);

  @override
  Widget build(BuildContext context) {
    final colors = AlambicColors.of(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapUp: (details) =>
          Navigator.of(context).pop(hole.contains(details.globalPosition)),
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(painter: _DimPainter(hole, _radius)),
          ),
          Positioned.fromRect(
            rect: hole,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.all(_radius),
                  border: Border.all(color: colors.accent, width: 2),
                ),
              ),
            ),
          ),
          Positioned(
            left: 24,
            right: 24,
            top: hole.bottom + 16,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: colors.surfaceRaised,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                message,
                style: TextStyle(
                  fontSize: 16,
                  height: 1.4,
                  color: colors.textPrimary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Dark over everything but a rounded [hole].
class _DimPainter extends CustomPainter {
  const _DimPainter(this.hole, this.radius);

  final Rect hole;
  final Radius radius;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path.combine(
      PathOperation.difference,
      Path()..addRect(Offset.zero & size),
      Path()..addRRect(RRect.fromRectAndRadius(hole, radius)),
    );
    canvas.drawPath(path, Paint()..color = const Color(0xB3000000));
  }

  @override
  bool shouldRepaint(_DimPainter oldDelegate) =>
      oldDelegate.hole != hole || oldDelegate.radius != radius;
}
