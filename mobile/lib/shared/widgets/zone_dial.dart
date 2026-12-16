import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'instrument.dart';

/// The diesel register's dial, for any reading with zones: a dim track in
/// coloured zones, a lit arc up to the needle in its zone's colours, labels
/// at the major ticks, and the reading between the dial's legs.
///
/// Drawn as DieselGauge is (fleet/widgets/diesel_visuals.dart), so the QA
/// dials read as the same instrument. Dark in both themes, as the panel is.
class ZoneDial extends StatelessWidget {
  const ZoneDial({
    super.key,
    required this.fraction,
    required this.zones,
    required this.tone,
    required this.labels,
    required this.reading,
    required this.caption,
    required this.semantics,
    this.width = 170,
  });

  /// Where the needle points, 0 to 1 along the arc.
  final double fraction;

  /// (from, to, colour) along the arc, 0 to 1.
  final List<(double, double, Color)> zones;

  /// The lit arc's colours: the zone the needle is in.
  final PanelTone tone;

  /// (position 0 to 1, text) at the major ticks.
  final List<(double, String)> labels;
  final String reading;
  final String caption;
  final String semantics;
  final double width;

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final scale = width / 264;
    final height = 214 * scale;
    return Semantics(
      label: semantics,
      excludeSemantics: true,
      child: SizedBox(
        width: width,
        height: height,
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: fraction.clamp(0.0, 1.0).toDouble()),
          duration: still ? Duration.zero : const Duration(milliseconds: 1100),
          curve: Curves.easeOutCubic,
          builder: (context, t, child) => CustomPaint(
            painter: _ZonePainter(
              fraction: t,
              zones: zones,
              tone: tone,
              labels: labels,
              scale: scale,
              labelStyle: Theme.of(context).textTheme.labelSmall!.copyWith(
                    color: PanelInk.faint,
                    fontWeight: FontWeight.w700,
                    fontSize: 10.5 * math.max(scale, 0.8),
                  ),
            ),
            child: child,
          ),
          child: Padding(
            padding: EdgeInsets.fromLTRB(46 * scale, 132 * scale, 46 * scale, 0),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.topCenter,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    reading,
                    style: const TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                      color: PanelInk.ink,
                      height: 1.1,
                      shadows: [Shadow(color: Color(0x9938BDF8), blurRadius: 14)],
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    caption,
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xD9BAE6FD)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Flutter measures angles clockwise from three o'clock. The dial opens at the
// bottom: it starts at seven o'clock and sweeps 240 degrees to five o'clock.
const _start = 150 * math.pi / 180;
const _sweep = 240 * math.pi / 180;

class _ZonePainter extends CustomPainter {
  _ZonePainter({
    required this.fraction,
    required this.zones,
    required this.tone,
    required this.labels,
    required this.scale,
    required this.labelStyle,
  });

  final double fraction;
  final List<(double, double, Color)> zones;
  final PanelTone tone;
  final List<(double, String)> labels;
  final double scale;
  final TextStyle labelStyle;

  @override
  void paint(Canvas canvas, Size size) {
    final r = 86.0 * scale;
    final width = 14.0 * scale;
    final c = Offset(size.width / 2, 22 * scale + r);
    final rect = Rect.fromCircle(center: c, radius: r);

    canvas.drawArc(
      rect, _start, _sweep, false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 28 * scale
        ..strokeCap = StrokeCap.round
        ..color = const Color(0x0FFFFFFF),
    );
    for (final (from, to, color) in zones) {
      canvas.drawArc(
        rect, _start + _sweep * from, _sweep * (to - from), false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = width
          ..strokeCap = StrokeCap.butt
          ..color = color,
      );
    }
    if (fraction > 0.004) {
      final shader = SweepGradient(
        colors: [tone.from, tone.to],
        startAngle: 0,
        endAngle: _sweep * fraction,
        transform: const GradientRotation(_start),
      ).createShader(rect);
      canvas.drawArc(
        rect, _start, _sweep * fraction, false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = width + 6 * scale
          ..strokeCap = StrokeCap.round
          ..color = tone.glow
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, 9 * scale),
      );
      canvas.drawArc(
        rect, _start, _sweep * fraction, false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = width
          ..strokeCap = StrokeCap.round
          ..shader = shader,
      );
    }

    // Minor ticks every twentieth of the arc; a label at each given position.
    const steps = 20;
    for (var i = 0; i <= steps; i++) {
      final a = _start + _sweep * i / steps;
      final dir = Offset(math.cos(a), math.sin(a));
      final outer = r - width / 2 - 4 * scale;
      canvas.drawLine(
        c + dir * (outer - 4 * scale), c + dir * outer,
        Paint()
          ..strokeWidth = 1
          ..strokeCap = StrokeCap.round
          ..color = const Color(0x59FFFFFF),
      );
    }
    for (final (at, label) in labels) {
      final a = _start + _sweep * at;
      final dir = Offset(math.cos(a), math.sin(a));
      final outer = r - width / 2 - 4 * scale;
      canvas.drawLine(
        c + dir * (outer - 10 * scale), c + dir * outer,
        Paint()
          ..strokeWidth = 2
          ..strokeCap = StrokeCap.round
          ..color = const Color(0xD9FFFFFF),
      );
      final text = TextPainter(text: TextSpan(text: label, style: labelStyle), textDirection: TextDirection.ltr)..layout();
      final p = c + dir * (r + width / 2 + 13 * scale);
      text.paint(canvas, p - Offset(text.width / 2, text.height / 2));
    }

    // The needle and its hub, as on the diesel dial.
    final a = _start + _sweep * fraction;
    final length = r - 16 * scale;
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(a);
    final needle = Path()
      ..moveTo(-12 * scale, -3.2 * scale)
      ..lineTo(length, -1 * scale)
      ..quadraticBezierTo(length + 2.5 * scale, 0, length, 1 * scale)
      ..lineTo(-12 * scale, 3.2 * scale)
      ..close();
    canvas.drawPath(needle, Paint()..color = const Color(0xE67DD3FC)..maskFilter = MaskFilter.blur(BlurStyle.normal, 6 * scale));
    canvas.drawPath(
      needle,
      Paint()..shader = const LinearGradient(colors: [PanelInk.sky, Colors.white]).createShader(Rect.fromLTWH(-12 * scale, -4 * scale, length + 14 * scale, 8 * scale)),
    );
    canvas.restore();
    canvas.drawCircle(c, 12 * scale, Paint()..color = const Color(0xCC7DD3FC)..maskFilter = MaskFilter.blur(BlurStyle.normal, 7 * scale));
    canvas.drawCircle(c, 10 * scale, Paint()..color = const Color(0xFF0F172A));
    canvas.drawCircle(c, 10 * scale, Paint()..style = PaintingStyle.stroke..strokeWidth = 4 * scale..color = PanelInk.sky);
  }

  @override
  bool shouldRepaint(_ZonePainter old) =>
      old.fraction != fraction || old.tone != tone || old.zones != zones || old.labels != labels || old.scale != scale || old.labelStyle != labelStyle;
}
