import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../theme/app_theme.dart';

/// The FixIt mark: a rounded hexagonal badge with a forged lightning-wrench
/// bolt and an orbital ring — futuristic, minimal, professional.
class FxLogo extends StatelessWidget {
  final double size;
  final bool dark; // draw for dark backgrounds
  const FxLogo({super.key, this.size = 96, this.dark = true});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(size: Size.square(size), painter: _FxLogoPainter(dark: dark));
  }
}

class _FxLogoPainter extends CustomPainter {
  final bool dark;
  _FxLogoPainter({required this.dark});

  Path _hex(Offset c, double r, double round) {
    final path = Path();
    for (int i = 0; i < 6; i++) {
      final a = math.pi / 6 + i * math.pi / 3;
      final p = c + Offset(math.cos(a), math.sin(a)) * r;
      if (i == 0) {
        path.moveTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }
    path.close();
    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2;

    // Badge
    final badge = Paint()
      ..shader = const LinearGradient(
        colors: [FxColors.gold, FxColors.goldDeep],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Rect.fromCircle(center: c, radius: r));
    canvas.drawPath(_hex(c, r * .78, 6), badge);

    // Inner hex line
    final line = Paint()
      ..color = FxColors.ink.withOpacity(.25)
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * .045;
    canvas.drawPath(_hex(c, r * .62, 4), line);

    // Lightning-wrench bolt
    final bolt = Path()
      ..moveTo(c.dx + r * .10, c.dy - r * .46)
      ..lineTo(c.dx - r * .26, c.dy + r * .06)
      ..lineTo(c.dx - r * .02, c.dy + r * .06)
      ..lineTo(c.dx - r * .12, c.dy + r * .46)
      ..lineTo(c.dx + r * .28, c.dy - r * .08)
      ..lineTo(c.dx + r * .04, c.dy - r * .08)
      ..close();
    canvas.drawPath(bolt, Paint()..color = FxColors.ink);

    // Orbital ring
    final ring = Paint()
      ..color = (dark ? Colors.white : FxColors.ink).withOpacity(.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * .05
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(Rect.fromCircle(center: c, radius: r * .93), -math.pi / 3,
        math.pi * 1.25, false, ring);
    // Orbit node
    final nodeAngle = -math.pi / 3 + math.pi * 1.25;
    final node = c + Offset(math.cos(nodeAngle), math.sin(nodeAngle)) * r * .93;
    canvas.drawCircle(node, r * .07, Paint()..color = FxColors.forestBright);
  }

  @override
  bool shouldRepaint(covariant _FxLogoPainter old) => old.dark != dark;
}

/// Live clock — updates every second. "Timer section" for the current time.
class LiveClock extends StatefulWidget {
  final bool compact;
  final Color? color;
  const LiveClock({super.key, this.compact = false, this.color});

  @override
  State<LiveClock> createState() => _LiveClockState();
}

class _LiveClockState extends State<LiveClock> {
  late Timer _t;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    _t = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _t.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = widget.color ?? theme.colorScheme.onSurface;
    if (widget.compact) {
      return Text(DateFormat('h:mm:ss a').format(_now),
          style: theme.textTheme.titleLarge?.copyWith(
              color: color, fontFeatures: const [FontFeature.tabularFigures()]));
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.colorScheme.outline),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.schedule_rounded, size: 20, color: FxColors.forestBright),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(DateFormat('h:mm:ss a').format(_now),
                  style: theme.textTheme.titleLarge?.copyWith(
                      color: color,
                      fontFeatures: const [FontFeature.tabularFigures()])),
              Text(DateFormat('EEEE, d MMMM yyyy').format(_now),
                  style: theme.textTheme.bodySmall),
            ],
          ),
        ],
      ),
    );
  }
}
