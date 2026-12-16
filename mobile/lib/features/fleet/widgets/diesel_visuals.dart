import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../shared/theme/tokens.dart';
import '../../../shared/widgets/instrument.dart';
import '../diesel_provider.dart';

/// The diesel register's dial, hero card and stock banner.
///
/// They copy the website's look on purpose: a dark instrument panel with a
/// fuel-gauge dial, so the store keeper reads the same picture on the phone
/// and on the laptop. The panel is dark in both app themes, as an instrument
/// is, so its colours are fixed rather than taken from the theme.

/// Per level: the dial's bright arc runs between these two, and glows in the third.
typedef _Tone = PanelTone;

const _tones = {
  CoverLevel.low: PanelTone.low,
  CoverLevel.watch: PanelTone.watch,
  CoverLevel.good: PanelTone.good,
  CoverLevel.unknown: PanelTone.neutral,
};

const _ink = PanelInk.ink;
const _inkSoft = PanelInk.soft;
const _inkFaint = PanelInk.faint;
const _sky = PanelInk.sky;

// Flutter measures angles clockwise from three o'clock. The dial opens at the
// bottom: it starts at seven o'clock and sweeps 240 degrees to five o'clock.
const _start = 150 * math.pi / 180;
const _sweep = 240 * math.pi / 180;

/// A fuel-gauge dial. The needle is days of diesel left at the recent rate of
/// issue (red under 2, amber under 4); the litres in stock sit under it. With
/// no recent issues there is no rate, so the needle rests at the end and the
/// dial says so. The needle swings up from empty when the screen opens,
/// unless the phone asks for reduced motion.
class DieselGauge extends StatelessWidget {
  const DieselGauge(
      {super.key,
      required this.litres,
      required this.days,
      required this.dailyAverage,
      this.fuelType = 'diesel'});

  final double litres;
  final double? days;
  final double? dailyAverage;
  final String fuelType;

  static const _size = Size(264, 214);

  @override
  Widget build(BuildContext context) {
    final level = coverLevel(days);
    final fuel = fuelType == 'petrol' ? 'petrol' : 'diesel';
    final target =
        days == null ? 1.0 : (days!.clamp(0, gaugeDays) / gaugeDays).toDouble();
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final label = '${litresLabel(litres)} of $fuel in stock'
        '${days == null ? '' : ', about ${days!.toStringAsFixed(1)} days at ${litresLabel(dailyAverage ?? 0)} a day'}';
    final daysLine = days == null
        ? 'no recent issues'
        : '${days! == days!.roundToDouble() ? days!.toStringAsFixed(0) : days!.toStringAsFixed(1)} days left';
    final amount = litresLabel(litres);
    final number = amount.substring(0, amount.length - 2);

    return Semantics(
      label: label,
      excludeSemantics: true,
      child: SizedBox.fromSize(
        size: _size,
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: target),
          duration: still ? Duration.zero : const Duration(milliseconds: 1100),
          curve: Curves.easeOutCubic,
          builder: (context, t, child) => CustomPaint(
            painter: _DialPainter(
              fraction: t,
              tone: _tones[level]!,
              labelStyle: Theme.of(context).textTheme.labelSmall!.copyWith(
                    color: _inkFaint,
                    fontWeight: FontWeight.w700,
                    fontSize: 10.5,
                  ),
            ),
            child: child,
          ),
          // The reading, between the dial's legs and under the needle's hub.
          child: Padding(
            padding: const EdgeInsets.fromLTRB(54, 136, 54, 0),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.topCenter,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text.rich(
                    TextSpan(children: [
                      TextSpan(text: number),
                      const TextSpan(
                        text: ' L',
                        style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: _inkSoft),
                      ),
                    ]),
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w800,
                      color: _ink,
                      height: 1.1,
                      shadows: [
                        Shadow(color: Color(0x9938BDF8), blurRadius: 14)
                      ],
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    daysLine,
                    style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xD9BAE6FD)),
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

class _DialPainter extends CustomPainter {
  _DialPainter(
      {required this.fraction, required this.tone, required this.labelStyle});

  /// Where the needle is, 0 (empty) to 1 (10+ days).
  final double fraction;
  final _Tone tone;
  final TextStyle labelStyle;

  static const _width = 14.0;

  @override
  void paint(Canvas canvas, Size size) {
    const r = 86.0;
    final c = Offset(size.width / 2, 22 + r);
    final rect = Rect.fromCircle(center: c, radius: r);

    // A soft halo track behind the dial.
    canvas.drawArc(
      rect,
      _start,
      _sweep,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 28
        ..strokeCap = StrokeCap.round
        ..color = const Color(0x0FFFFFFF),
    );

    // The zones, dimmed: red under 2 days, amber under 4, green beyond.
    const zones = [
      (0.0, 0.2, Color(0x52EF4444)),
      (0.2, 0.4, Color(0x52F59E0B)),
      (0.4, 1.0, Color(0x4710B981)),
    ];
    for (final (from, to, color) in zones) {
      canvas.drawArc(
        rect,
        _start + _sweep * from,
        _sweep * (to - from),
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = _width
          ..strokeCap = StrokeCap.butt
          ..color = color,
      );
    }

    // The lit part up to the needle, in the colour of the zone it is in.
    if (fraction > 0.004) {
      final shader = SweepGradient(
        colors: [tone.from, tone.to],
        startAngle: 0,
        endAngle: _sweep * fraction,
        transform: const GradientRotation(_start),
      ).createShader(rect);
      canvas.drawArc(
        rect,
        _start,
        _sweep * fraction,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = _width + 6
          ..strokeCap = StrokeCap.round
          ..color = tone.glow
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9),
      );
      canvas.drawArc(
        rect,
        _start,
        _sweep * fraction,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = _width
          ..strokeCap = StrokeCap.round
          ..shader = shader,
      );
    }

    // Ticks every half day inside the arc, longer and brighter every 2 days,
    // with the day count outside.
    const steps = 20;
    for (var i = 0; i <= steps; i++) {
      final a = _start + _sweep * i / steps;
      final major = i % 4 == 0;
      final dir = Offset(math.cos(a), math.sin(a));
      const outer = r - _width / 2 - 4;
      final inner = outer - (major ? 10 : 4);
      canvas.drawLine(
        c + dir * inner,
        c + dir * outer,
        Paint()
          ..strokeWidth = major ? 2 : 1
          ..strokeCap = StrokeCap.round
          ..color = major ? const Color(0xD9FFFFFF) : const Color(0x59FFFFFF),
      );
      if (major) {
        final days = gaugeDays * i / steps;
        final text = TextPainter(
          text: TextSpan(
              text: days == gaugeDays
                  ? '${days.round()}+ d'
                  : '${days.round()} d',
              style: labelStyle),
          textDirection: TextDirection.ltr,
        )..layout();
        final at = c + dir * (r + _width / 2 + 13);
        text.paint(canvas, at - Offset(text.width / 2, text.height / 2));
      }
    }

    // The needle: tapered, white into sky blue, glowing.
    final a = _start + _sweep * fraction;
    const length = r - 16;
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(a);
    final needle = Path()
      ..moveTo(-12, -3.2)
      ..lineTo(length, -1)
      ..quadraticBezierTo(length + 2.5, 0, length, 1)
      ..lineTo(-12, 3.2)
      ..close();
    canvas.drawPath(
      needle,
      Paint()
        ..color = const Color(0xE67DD3FC)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
    canvas.drawPath(
      needle,
      Paint()
        ..shader = const LinearGradient(colors: [_sky, Colors.white])
            .createShader(const Rect.fromLTWH(-12, -4, length + 14, 8)),
    );
    canvas.restore();

    // The hub.
    canvas.drawCircle(
      c,
      12,
      Paint()
        ..color = const Color(0xCC7DD3FC)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
    );
    canvas.drawCircle(c, 10, Paint()..color = const Color(0xFF0F172A));
    canvas.drawCircle(
      c,
      10,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..color = _sky,
    );
  }

  @override
  bool shouldRepaint(_DialPainter old) =>
      old.fraction != fraction ||
      old.tone != tone ||
      old.labelStyle != labelStyle;
}

/// A rounded pill saying how worried to be, with a dot in the level's colour.
class CoverChip extends StatelessWidget {
  const CoverChip({super.key, required this.level, this.fuelType = 'diesel'});

  final CoverLevel level;
  final String fuelType;

  @override
  Widget build(BuildContext context) =>
      PanelChip(label: coverLevelLabel(level, fuel: fuelType), tone: _tones[level]!);
}

/// The Stock tab's opening panel: the dial, how long the diesel lasts, and
/// the month in four frosted tiles.
class DieselStockHero extends StatelessWidget {
  const DieselStockHero({super.key, required this.state});

  final DieselState state;

  @override
  Widget build(BuildContext context) {
    final level = coverLevel(state.daysOfCover);
    final tiles = [
      GlassTile(
        icon: Icons.history_rounded,
        tone: const Color(0xFF94A3B8),
        label: 'Brought forward',
        value: litresLabel(state.openingStock),
      ),
      GlassTile(
        icon: Icons.shopping_cart_outlined,
        tone: const Color(0xFF34D399),
        label: 'Purchased',
        value: litresLabel(state.receivedThisMonth),
      ),
      GlassTile(
        icon: Icons.local_gas_station_outlined,
        tone: const Color(0xFFFBBF24),
        label: 'Issued',
        value: litresLabel(state.issuedThisMonth),
      ),
      GlassTile(
        icon: Icons.speed_rounded,
        tone: const Color(0xFF60A5FA),
        label: 'Average a day',
        value:
            state.dailyAverage == null ? '—' : litresLabel(state.dailyAverage!),
      ),
    ];
    return HeroPanel(
      tone: _tones[level]!,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: Space.sm,
            runSpacing: Space.sm,
            children: [
              Text(
                state.isPetrol ? 'PETROL IN STOCK' : 'DIESEL IN STOCK',
                style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.4,
                    color: _inkSoft),
              ),
              CoverChip(level: level, fuelType: state.fuelType),
            ],
          ),
          const SizedBox(height: Space.xs),
          Center(
            child: DieselGauge(
                litres: state.stockNow,
                days: state.daysOfCover,
                dailyAverage: state.dailyAverage,
                fuelType: state.fuelType),
          ),
          Text(
            keepLastWords(coverText(
              dailyAverage: state.dailyAverage,
              daysOfCover: state.daysOfCover,
              windowDays: state.coverWindowDays,
              today: state.today,
              fuel: state.fuelType,
            )),
            textAlign: TextAlign.center,
            style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: _inkSoft,
                height: 1.35),
          ),
          const SizedBox(height: Space.lg),
          const Text(
            'THIS MONTH',
            style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.4,
                color: _inkFaint),
          ),
          const SizedBox(height: Space.sm),
          // Two by two, each pair the height of the taller tile.
          GlassTileGrid(tiles: tiles),
        ],
      ),
    );
  }
}

/// The Record tab's banner: the stock, how worried to be, and a bar of the
/// days left. Static, so it reads at a glance while the form is filled in.
class DieselStockBanner extends StatelessWidget {
  const DieselStockBanner({super.key, required this.state});

  final DieselState state;

  @override
  Widget build(BuildContext context) {
    final level = coverLevel(state.daysOfCover);
    final tone = _tones[level]!;
    final loading = state.isLoading && state.entries.isEmpty;
    final negative = state.stockNow < 0;
    final fill = state.daysOfCover == null
        ? 0.0
        : (state.daysOfCover! / gaugeDays).clamp(0.0, 1.0);
    return HeroPanel(
      tone: _tones[level]!,
      // Label over number, not beside it: at large system text a row squeezed
      // the label to one letter a line.
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const PanelIcon(icon: Icons.local_gas_station_outlined),
              const SizedBox(width: Space.sm),
              Flexible(
                child: Text('${state.capitalizedFuelNoun} in stock',
                    style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: _inkSoft)),
              ),
            ],
          ),
          const SizedBox(height: Space.xs),
          Text(
            loading ? '…' : litresLabel(state.stockNow),
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color: negative ? const Color(0xFFFCA5A5) : _ink,
              shadows: const [Shadow(color: Color(0x8038BDF8), blurRadius: 12)],
            ),
          ),
          if (!loading) ...[
            const SizedBox(height: Space.sm),
            CoverChip(level: level, fuelType: state.fuelType),
            const SizedBox(height: Space.md),
            // Days left, out of the dial's ten.
            GlowBar(fraction: fill, colors: [tone.from, tone.to], glow: tone.glow, onPanel: true, height: 8),
            const SizedBox(height: Space.sm),
            Text(
              keepLastWords(coverText(
                dailyAverage: state.dailyAverage,
                daysOfCover: state.daysOfCover,
                windowDays: state.coverWindowDays,
                today: state.today,
                fuel: state.fuelType,
              )),
              style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: _inkFaint,
                  height: 1.35),
            ),
          ],
        ],
      ),
    );
  }
}

/// A machine's month as a card: a coloured edge (green for our own, amber for
/// hired, as on the website), litres and fills, its share of all diesel issued as a glowing bar,
/// and where its burn figure came from.
class MachineUseCard extends StatelessWidget {
  const MachineUseCard(
      {super.key,
      required this.use,
      required this.totalIssued,
      this.fuelType = 'diesel'});

  final MachineUse use;
  final double totalIssued;
  final String fuelType;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // The website's colours: green into cyan for our own, amber into rose for hired.
    final tone = use.hired ? EdgeTone.amber : EdgeTone.green;
    final share =
        totalIssued > 0 ? (use.litres / totalIssued).clamp(0.0, 1.0) : 0.0;
    final burn = use.rateLabel != null
        ? '${use.rateLabel} · ${use.rateBasis}'
        : use.rateBasis.isEmpty
            ? (use.hired ? 'Hired · ${use.ownerName}' : 'Own')
            : 'Burn not known: ${use.rateBasis}';
    return EdgeCard(
      tone: tone,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: Space.sm,
            runSpacing: Space.xs,
            children: [
              Text(use.name,
                  style: theme.textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.w700)),
              Text(
                litresLabel(use.litres),
                style: theme.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w800, color: tone.from),
              ),
            ],
          ),
          const SizedBox(height: Space.xs),
          Text(burn, style: theme.textTheme.bodySmall),
          const SizedBox(height: Space.sm),
          GlowBar(fraction: share, colors: [tone.from, tone.to]),
          const SizedBox(height: Space.xs),
          Text(
            '${use.fills} fill${use.fills == 1 ? '' : 's'} · ${(share * 100).round()}% of the ${fuelType == 'petrol' ? 'petrol' : 'diesel'} issued'
            '${use.hired && use.ownerName != null ? ' · ${use.ownerName}' : ''}',
            style: theme.textTheme.labelSmall,
          ),
        ],
      ),
    );
  }
}

/// The advance with the filling station as a fuel card: what is left, how much
/// diesel that buys, and a bar of how much of everything paid is still unused.
/// Below it, the totals. Managers and accounts record payments on the app or the website.
class PumpCard extends StatelessWidget {
  const PumpCard({super.key, required this.pump});

  final PumpSummary pump;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final overdrawn = pump.warning == 'overdrawn';
    final low = pump.warning == 'low';
    final meter = low || overdrawn
        ? const [Color(0xFFF97316), Color(0xFFFACC15)]
        : const [Color(0xFF10B981), Color(0xFF2DD4BF)];
    final last = pump.lastPaymentAmount == null
        ? 'None yet'
        : [
            if (pump.lastPaymentDate != null) _dayMonth(pump.lastPaymentDate!),
            if (pump.lastPaymentMode != null) pump.lastPaymentMode!,
            if (pump.lastPaymentReference != null) pump.lastPaymentReference!,
          ].join(' · ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: panelRadius,
            boxShadow: [
              BoxShadow(
                color: (overdrawn
                        ? const Color(0xFFEF4444)
                        : const Color(0xFFF59E0B))
                    .withValues(alpha: 0.22),
                blurRadius: 30,
                spreadRadius: -6,
                offset: const Offset(0, 14),
              ),
              const BoxShadow(
                  color: Color(0x66020617),
                  blurRadius: 16,
                  offset: Offset(0, 8)),
            ],
          ),
          child: ClipRRect(
            borderRadius: panelRadius,
            child: Stack(
              children: [
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: overdrawn
                          ? const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                Color(0xFF1A0B12),
                                Color(0xFF3B0F1C),
                                Color(0xFF2A0F0F)
                              ],
                            )
                          : panelGradient,
                    ),
                  ),
                ),
                Positioned(
                  top: -60,
                  right: -50,
                  child: PanelOrb(
                      size: 180,
                      color: overdrawn
                          ? const Color(0x80EF4444)
                          : const Color(0x73F59E0B)),
                ),
                const Positioned(
                    bottom: -70,
                    left: -50,
                    child: PanelOrb(size: 170, color: Color(0x4D2DD4BF))),
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: panelRadius,
                      border: Border.all(color: const Color(0x24FFFFFF)),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(Space.lg + 2),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          // The card's chip.
                          Container(
                            width: 40,
                            height: 30,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(7),
                              gradient: const LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  Color(0xFFFDE68A),
                                  Color(0xFFF59E0B),
                                  Color(0xFFB45309)
                                ],
                              ),
                              boxShadow: const [
                                BoxShadow(
                                    color: Color(0x99F59E0B),
                                    blurRadius: 12,
                                    offset: Offset(0, 4))
                              ],
                            ),
                            child: Container(
                              margin: const EdgeInsets.symmetric(
                                  horizontal: 9, vertical: 7),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(4),
                                border:
                                    Border.all(color: const Color(0x73783510)),
                              ),
                            ),
                          ),
                          const Spacer(),
                          const Icon(Icons.local_gas_station_rounded,
                              color: Color(0xFFFBBF24),
                              size: 24,
                              shadows: [
                                Shadow(
                                    color: Color(0xA6FBBF24), blurRadius: 10),
                              ]),
                        ],
                      ),
                      const SizedBox(height: Space.md),
                      const Text(
                        'ADVANCE LEFT',
                        style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.4,
                            color: _inkSoft),
                      ),
                      const SizedBox(height: 2),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          rupeesLabel(pump.balance),
                          style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.w800,
                            color: overdrawn ? const Color(0xFFFECACA) : _ink,
                            shadows: [
                              Shadow(
                                  color: overdrawn
                                      ? const Color(0x99EF4444)
                                      : const Color(0x7338BDF8),
                                  blurRadius: 18),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: Space.xs),
                      Text(
                        keepLastWords(pumpStatusText(pump)),
                        style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Color(0xEBBAE6FD),
                            height: 1.4),
                      ),
                      const SizedBox(height: Space.md),
                      GlowBar(fraction: pump.unused, colors: meter, glow: meter.last.withValues(alpha: 0.7), onPanel: true, height: 8),
                      const SizedBox(height: Space.sm),
                      // Full width, so the two ends sit at the card's edges.
                      SizedBox(
                        width: double.infinity,
                        child: Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          spacing: Space.sm,
                          runSpacing: Space.xs,
                          children: [
                            Text(pump.supplierName,
                                style: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: _inkFaint)),
                            if (pump.balanceLitres != null)
                              Text(
                                  '${litresLabel(pump.balanceLitres!.toDouble())} paid for',
                                  style: const TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                      color: _inkFaint)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: Space.sm),
        StatCard(
          icon: Icons.account_balance_outlined,
          tone: const Color(0xFF10B981),
          label: 'Paid to the pump',
          value: rupeesLabel(pump.paid),
          sub: '${pump.payments} payment${pump.payments == 1 ? '' : 's'}',
        ),
        StatCard(
          icon: Icons.water_drop_outlined,
          tone: const Color(0xFFF59E0B),
          label: 'Diesel taken',
          value: litresLabel(pump.litresTaken),
          sub: 'Worth ${rupeesLabel(pump.taken)}',
        ),
        StatCard(
          icon: Icons.receipt_long_outlined,
          tone: const Color(0xFF3B82F6),
          label: 'Last payment',
          value: pump.lastPaymentAmount == null
              ? '—'
              : rupeesLabel(pump.lastPaymentAmount!),
          sub: last,
        ),
        Padding(
          padding: const EdgeInsets.only(top: Space.xs),
          child: Text(
            'Managers and accounts record payments to the pump, with the bank receipt, here or on the website.',
            style: theme.textTheme.bodySmall,
          ),
        ),
      ],
    );
  }
}

String _dayMonth(String iso) {
  final d = DateTime.tryParse(iso);
  if (d == null) return iso;
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec'
  ];
  return '${d.day} ${months[d.month - 1]}';
}
