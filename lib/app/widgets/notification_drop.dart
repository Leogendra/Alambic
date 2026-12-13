import 'package:material_ui/material_ui.dart';

import '../theme/alambic_colors.dart';

const Duration _flight = Duration(milliseconds: 900);

/// Size of the drop at the start of its flight.
const double _dropSize = 40;

/// Sends a drop from [from], a point of the screen, up to the status bar,
/// over [overlay], as if the app sent its notification from there. The drop
/// belongs to the overlay, so it outlives the screen it left. Nothing plays
/// when the system asks for no animation.
void sendNotificationDrop(OverlayState overlay, {required Offset from}) {
  if (MediaQuery.disableAnimationsOf(overlay.context)) {
    return;
  }
  final box = overlay.context.findRenderObject()! as RenderBox;
  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (context) => NotificationDrop(
      from: box.globalToLocal(from),
      onDone: () => entry.remove(),
    ),
  );
  overlay.insert(entry);
}

/// A ring spreading from [from], then a drop rising from it to the top of
/// the screen, shrinking and fading as it reaches the status bar.
class NotificationDrop extends StatefulWidget {
  const NotificationDrop({required this.from, required this.onDone, super.key});

  final Offset from;
  final VoidCallback onDone;

  @override
  State<NotificationDrop> createState() => _NotificationDropState();
}

class _NotificationDropState extends State<NotificationDrop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: _flight)
        ..addStatusListener((status) {
          if (status == AnimationStatus.completed) {
            widget.onDone();
          }
        })
        ..forward();

  static const _ring = Interval(0, 0.35, curve: Curves.easeOut);
  static const _rise = Interval(0.1, 1, curve: Curves.easeInCubic);
  static const _sway = Interval(0.1, 1, curve: Curves.easeOut);
  static const _fade = Interval(0.75, 1);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = AlambicColors.of(context);
    final size = MediaQuery.sizeOf(context);
    final target = Offset(
      size.width / 2,
      MediaQuery.paddingOf(context).top + 8,
    );
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final t = _controller.value;
          final rise = _rise.transform(t);
          final center = Offset(
            widget.from.dx + (target.dx - widget.from.dx) * _sway.transform(t),
            widget.from.dy + (target.dy - widget.from.dy) * rise,
          );
          final ring = _ring.transform(t);
          final dropSize = _dropSize * (1 - 0.5 * rise);
          return Stack(
            children: [
              Positioned(
                left: widget.from.dx - _dropSize,
                top: widget.from.dy - _dropSize,
                child: Opacity(
                  opacity: 1 - ring,
                  child: Container(
                    width: _dropSize * 2,
                    height: _dropSize * 2,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: colors.accent, width: 2),
                    ),
                    transform: Matrix4.diagonal3Values(
                      0.4 + 0.6 * ring,
                      0.4 + 0.6 * ring,
                      1,
                    ),
                    transformAlignment: Alignment.center,
                  ),
                ),
              ),
              Positioned(
                left: center.dx - dropSize / 2,
                top: center.dy - dropSize / 2,
                child: Opacity(
                  opacity: 1 - _fade.transform(t),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: colors.accent,
                      shape: BoxShape.circle,
                      boxShadow: const [
                        BoxShadow(blurRadius: 8, color: Color(0x40000000)),
                      ],
                    ),
                    child: SizedBox.square(
                      dimension: dropSize,
                      child: Icon(
                        Icons.water_drop_outlined,
                        size: dropSize * 0.55,
                        color: colors.onAccent,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
