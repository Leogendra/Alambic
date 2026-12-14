import 'package:material_ui/material_ui.dart';

import '../theme/alambic_colors.dart';

const Duration _arrival = Duration(milliseconds: 900);
const Duration _fade = Duration(milliseconds: 300);
const Duration _leaving = Duration(milliseconds: 200);

/// Space between the frame and what it frames.
const EdgeInsets _framePadding = EdgeInsets.symmetric(
  horizontal: 50,
  vertical: 20,
);

/// Dims the whole screen but [target], a widget already laid out, and shows
/// [message] under it. The frame closes on [frame] when given, a part of
/// [target], while a touch anywhere on [target] counts as touching it. After a short pause, a frame closes onto [target] as
/// the screen dims, [message] rises under it, then a ring goes out of
/// [target] until the user touches the screen. When the system asks for no
/// animation, it only fades in. Completes with `true` when [target] is
/// touched, and `false` when the user touches elsewhere or goes back.
Future<bool> showSpotlight(
  BuildContext context, {
  required GlobalKey target,
  GlobalKey? frame,
  required String message,
}) async {
  final area = _globalRect(target);
  final framed = frame == null ? area : _globalRect(frame);
  if (area == null || framed == null) {
    return false;
  }
  final still = MediaQuery.disableAnimationsOf(context);
  final touched = await Navigator.of(context).push<bool>(
    PageRouteBuilder<bool>(
      opaque: false,
      barrierDismissible: false,
      transitionDuration: still ? _fade : _arrival,
      reverseTransitionDuration: _leaving,
      pageBuilder: (context, animation, _) => Material(
        type: MaterialType.transparency,
        child: _Spotlight(
          hole: _framePadding.inflateRect(framed),
          touchArea: area,
          message: message,
          arrival: still ? kAlwaysCompleteAnimation : animation,
          pulses: !still,
        ),
      ),
      transitionsBuilder: (context, animation, _, child) => still
          ? FadeTransition(opacity: animation, child: child)
          : child,
    ),
  );
  return touched ?? false;
}

Rect? _globalRect(GlobalKey key) {
  final box = key.currentContext?.findRenderObject() as RenderBox?;
  if (box == null || !box.hasSize) {
    return null;
  }
  return box.localToGlobal(Offset.zero) & box.size;
}

class _Spotlight extends StatefulWidget {
  const _Spotlight({
    required this.hole,
    required this.touchArea,
    required this.message,
    required this.arrival,
    required this.pulses,
  });

  /// The framed part of the target.
  final Rect hole;

  /// Where a touch counts as a touch on the target, at least [hole].
  final Rect touchArea;
  final String message;

  /// Runs from 0 to 1 as the spotlight arrives, and back as it leaves.
  final Animation<double> arrival;

  /// Whether a ring goes out of [hole] once the spotlight has arrived.
  final bool pulses;

  @override
  State<_Spotlight> createState() => _SpotlightState();
}

class _SpotlightState extends State<_Spotlight>
    with SingleTickerProviderStateMixin {
  static const Duration _pulsePeriod = Duration(milliseconds: 1600);
  static const Interval _rise = Interval(0.65, 1, curve: Curves.easeOutCubic);
  static const double _riseHeight = 12;

  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: _pulsePeriod,
  );
  late final CurvedAnimation _rising = CurvedAnimation(
    parent: widget.arrival,
    curve: _rise,
  );

  @override
  void initState() {
    super.initState();
    widget.arrival.addStatusListener(_onArrival);
    _onArrival(widget.arrival.status);
  }

  void _onArrival(AnimationStatus status) {
    if (status == AnimationStatus.completed && widget.pulses) {
      _pulse.repeat();
    } else {
      _pulse.reset();
    }
  }

  @override
  void dispose() {
    widget.arrival.removeStatusListener(_onArrival);
    _rising.dispose();
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = AlambicColors.of(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapUp: (details) => Navigator.of(
        context,
      ).pop(widget.touchArea.contains(details.globalPosition)),
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _SpotlightPainter(
                hole: widget.hole,
                arrival: widget.arrival,
                pulse: _pulse,
                accent: colors.accent,
              ),
            ),
          ),
          Positioned(
            left: 24,
            right: 24,
            top: widget.hole.bottom + 16,
            child: FadeTransition(
              opacity: _rising,
              child: AnimatedBuilder(
                animation: _rising,
                builder: (context, child) => Transform.translate(
                  offset: Offset(0, _riseHeight * (1 - _rising.value)),
                  child: child,
                ),
                child: _bubble(colors),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _bubble(AlambicColors colors) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    decoration: BoxDecoration(
      color: colors.surfaceRaised,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Text(
      widget.message,
      style: TextStyle(fontSize: 16, height: 1.4, color: colors.textPrimary),
    ),
  );
}

/// Dark over everything but a rounded hole framed in [accent]. As [arrival]
/// runs, the frame closes from [_startScale] times the size of [hole] onto it while the dark
/// comes in. Each [pulse] sends a ring out of [hole].
class _SpotlightPainter extends CustomPainter {
  _SpotlightPainter({
    required Rect hole,
    required this.arrival,
    required this.pulse,
    required this.accent,
  }) : hole = RRect.fromRectAndRadius(hole, _radius),
       super(repaint: Listenable.merge([arrival, pulse]));

  static const Radius _radius = Radius.circular(14);
  static const Color _shade = Color(0x30000000);

  /// The pause lets the tab show first, undimmed, so that the dark reads as
  /// laid over it.
  static const Interval _dimming = Interval(0.28, 0.6, curve: Curves.easeOut);
  static const Interval _closing = Interval(
    0.28,
    1,
    curve: Curves.easeInOutCubic,
  );

  /// A ring in the first part of each pulse, then a rest.
  static const Interval _ring = Interval(0, 0.6, curve: Curves.easeOut);
  static const double _ringSpread = 10;

  /// The frame starts this many times the size of the hole.
  static const double _startScale = 1.1;

  final RRect hole;
  final Animation<double> arrival;
  final Animation<double> pulse;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final screen = Offset.zero & size;
    final dimmed = _dimming.transform(arrival.value);
    final frame = RRect.lerp(
      _widened(),
      hole,
      _closing.transform(arrival.value),
    )!;
    canvas.drawPath(
      Path.combine(
        PathOperation.difference,
        Path()..addRect(screen),
        Path()..addRRect(frame),
      ),
      Paint()..color = _shade.withValues(alpha: _shade.a * dimmed),
    );
    canvas.drawRRect(frame, _stroke(accent.withValues(alpha: dimmed)));
    final ring = _ring.transform(pulse.value);
    if (ring > 0 && ring < 1) {
      canvas.drawRRect(
        hole.inflate(_ringSpread * ring),
        _stroke(accent.withValues(alpha: 1 - ring)),
      );
    }
  }

  /// [hole] at [_startScale] of its size, around the same centre.
  RRect _widened() => RRect.fromRectAndRadius(
    Rect.fromCenter(
      center: hole.center,
      width: hole.width * _startScale,
      height: hole.height * _startScale,
    ),
    _radius * _startScale,
  );

  static Paint _stroke(Color color) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2
    ..color = color;

  @override
  bool shouldRepaint(_SpotlightPainter oldDelegate) =>
      oldDelegate.hole != hole ||
      oldDelegate.arrival != arrival ||
      oldDelegate.pulse != pulse ||
      oldDelegate.accent != accent;
}
