import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// The FixIt signature: a woven kente band used on screen edges,
/// headers and cards. Gold / green / red / ink blocks with thin weave lines.
class KenteStrip extends StatelessWidget {
  final double height;
  final bool vertical;
  const KenteStrip({super.key, this.height = 8, this.vertical = false});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: vertical ? double.infinity : height,
      width: vertical ? height : double.infinity,
      child: CustomPaint(painter: _KentePainter(vertical: vertical)),
    );
  }
}

class _KentePainter extends CustomPainter {
  final bool vertical;
  _KentePainter({this.vertical = false});

  static const colors = [
    FxColors.gold,
    FxColors.ink,
    FxColors.forest,
    FxColors.gold,
    FxColors.flagRed,
    FxColors.ink,
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final length = vertical ? size.height : size.width;
    final thickness = vertical ? size.width : size.height;
    const block = 26.0;
    var i = 0;
    for (double x = 0; x < length; x += block, i++) {
      final paint = Paint()..color = colors[i % colors.length];
      final rect = vertical
          ? Rect.fromLTWH(0, x, thickness, block)
          : Rect.fromLTWH(x, 0, block, thickness);
      canvas.drawRect(rect, paint);
      // weave line
      final weave = Paint()
        ..color = Colors.white.withOpacity(.22)
        ..strokeWidth = 1;
      if (vertical) {
        canvas.drawLine(Offset(thickness / 2, x), Offset(thickness / 2, x + block), weave);
      } else {
        canvas.drawLine(Offset(x, thickness / 2), Offset(x + block, thickness / 2), weave);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

/// Simplified Adinkra-inspired mark (concentric ring + cross + dot),
/// used as watermark on splash, empty states and card corners.
class AdinkraMark extends StatelessWidget {
  final double size;
  final Color? color;
  const AdinkraMark({super.key, this.size = 48, this.color});

  @override
  Widget build(BuildContext context) {
    final c = color ?? Theme.of(context).colorScheme.onSurface.withOpacity(.14);
    return CustomPaint(size: Size.square(size), painter: _AdinkraPainter(c));
  }
}

class _AdinkraPainter extends CustomPainter {
  final Color color;
  _AdinkraPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final r = size.width / 2;
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * .07
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, r * .86, stroke);
    canvas.drawCircle(center, r * .52, stroke);
    canvas.drawCircle(center, r * .12, Paint()..color = color);
    for (int i = 0; i < 4; i++) {
      final a = i * math.pi / 2 + math.pi / 4;
      final from = center + Offset(math.cos(a), math.sin(a)) * r * .52;
      final to = center + Offset(math.cos(a), math.sin(a)) * r * .86;
      canvas.drawLine(from, to, stroke);
    }
  }

  @override
  bool shouldRepaint(covariant _AdinkraPainter old) => old.color != color;
}

/// A themed screen scaffold: kente strip pinned to the top edge.
class KenteScaffold extends StatelessWidget {
  final Widget body;
  final PreferredSizeWidget? appBar;
  final Widget? bottomNavigationBar;
  final Widget? floatingActionButton;
  const KenteScaffold({
    super.key,
    required this.body,
    this.appBar,
    this.bottomNavigationBar,
    this.floatingActionButton,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBar,
      bottomNavigationBar: bottomNavigationBar,
      floatingActionButton: floatingActionButton,
      body: Column(
        children: [
          const KenteStrip(height: 6),
          Expanded(child: body),
        ],
      ),
    );
  }
}

/// Reusable status pill.
class StatusPill extends StatelessWidget {
  final String label;
  final Color color;
  const StatusPill(this.label, this.color, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(.14),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Text(label,
          style: Theme.of(context)
              .textTheme
              .bodySmall
              ?.copyWith(color: color, fontWeight: FontWeight.w700)),
    );
  }
}
