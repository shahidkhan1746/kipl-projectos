import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../theme/tokens.dart';

/// The app's instrument look, first drawn for the diesel register and now
/// shared by every screen.
///
/// The rules, so each screen reads the same way:
///
/// * **One hero panel per screen, at the top**: the figure that screen is for
///   (diesel left, hours on shift, tasks overdue), what it means in a line,
///   and the period in frosted tiles. It is a dark instrument panel in both
///   themes, as a gauge is, so its colours are fixed rather than themed.
/// * **Records are cards, not ruled rows**: a coloured edge says what kind of
///   record it is (own or hired, done or blocked), the figure that matters is
///   set large in that colour, and a glowing bar shows a share where one helps.
/// * **Status is a pill with a lit dot**, never colour alone: the words say it.
/// * **Notes are tinted boxes with an icon**, in the theme's status colours.
///
/// Everything is spaced on [Space] and rounded on [Radii]; the panel takes
/// the sheet radius because it is the one surface that is not a card.

/// A level's colours: a bar or arc runs [from] → [to] and glows in [glow].
@immutable
class PanelTone {
  const PanelTone(this.from, this.to, this.glow);

  final Color from;
  final Color to;
  final Color glow;

  /// Red into orange: act now.
  static const low = PanelTone(Color(0xFFEF4444), Color(0xFFF97316), Color(0xBFEF4444));

  /// Orange into yellow: keep an eye on it.
  static const watch = PanelTone(Color(0xFFF97316), Color(0xFFFACC15), Color(0x99FACC15));

  /// Green into teal: all well.
  static const good = PanelTone(Color(0xFF10B981), Color(0xFF2DD4BF), Color(0xA62DD4BF));

  /// Slate: nothing to say yet.
  static const neutral = PanelTone(Color(0xFF64748B), Color(0xFF94A3B8), Color(0x6694A3B8));

  /// Blue into sky: information, in progress.
  static const info = PanelTone(Color(0xFF3B82F6), Color(0xFF38BDF8), Color(0x9938BDF8));
}

/// Ink on the dark panel. Fixed: the panel is dark in both themes.
class PanelInk {
  const PanelInk._();

  static const ink = Color(0xFFF8FAFC);
  static const soft = Color(0xCCE2E8F0);
  static const faint = Color(0x99CBD5E1);
  static const sky = Color(0xFF7DD3FC);
  static const danger = Color(0xFFFCA5A5);
}

/// Tile and icon accents on the panel.
class PanelAccent {
  const PanelAccent._();

  static const slate = Color(0xFF94A3B8);
  static const green = Color(0xFF34D399);
  static const amber = Color(0xFFFBBF24);
  static const blue = Color(0xFF60A5FA);
  static const red = Color(0xFFF87171);
  static const violet = Color(0xFFA78BFA);
}

/// Edge colours for record cards: each kind runs from one to the next, as on
/// the website.
class EdgeTone {
  const EdgeTone(this.from, this.to);

  final Color from;
  final Color to;

  /// Ours, done, present.
  static const green = EdgeTone(Color(0xFF10B981), Color(0xFF06B6D4));

  /// Hired, waiting, due soon.
  static const amber = EdgeTone(Color(0xFFF59E0B), Color(0xFFF43F5E));

  /// Blocked, overdue, rejected.
  static const red = EdgeTone(Color(0xFFEF4444), Color(0xFFF97316));

  /// In progress, submitted.
  static const blue = EdgeTone(Color(0xFF3B82F6), Color(0xFF06B6D4));

  /// Nothing yet: to do, draft.
  static const slate = EdgeTone(Color(0xFF64748B), Color(0xFF94A3B8));

  /// Approvals and people.
  static const violet = EdgeTone(Color(0xFF8B5CF6), Color(0xFF3B82F6));
}

/// The deep navy into the teal of a tank's sight glass.
const panelGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0xFF0B1220), Color(0xFF0F2742), Color(0xFF0B3A44)],
  stops: [0, 0.55, 1],
);

const panelRadius = BorderRadius.all(Radii.sheet);

/// Joins the last two words with a no-break space, so a wrapped sentence
/// never leaves one word alone on its last line ("runs out around 25 / Nov").
String keepLastWords(String text) {
  final i = text.lastIndexOf(' ');
  return i < 0 ? text : '${text.substring(0, i)} ${text.substring(i + 1)}';
}

/// A blurred light behind the glass.
class PanelOrb extends StatelessWidget {
  const PanelOrb({super.key, required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => ImageFiltered(
        imageFilter: ui.ImageFilter.blur(sigmaX: 36, sigmaY: 36),
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(shape: BoxShape.circle, color: color),
        ),
      );
}

/// The dark instrument panel: the gradient, two lights, a third in the
/// level's colour, a hairline of light along the edge, and a glow beneath in
/// the level's colour.
class HeroPanel extends StatelessWidget {
  const HeroPanel({super.key, required this.tone, required this.child});

  final PanelTone tone;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: panelRadius,
        boxShadow: [
          BoxShadow(
              color: tone.glow.withValues(alpha: 0.22),
              blurRadius: 36,
              spreadRadius: -6,
              offset: const Offset(0, 14)),
          const BoxShadow(color: Color(0x66020617), blurRadius: 16, offset: Offset(0, 8)),
        ],
      ),
      child: ClipRRect(
        borderRadius: panelRadius,
        child: Stack(
          children: [
            const Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(gradient: panelGradient))),
            const Positioned(top: -50, right: -40, child: PanelOrb(size: 170, color: Color(0x6638BDF8))),
            const Positioned(bottom: -60, left: -50, child: PanelOrb(size: 170, color: Color(0x4D2DD4BF))),
            Positioned(top: 40, left: -30, child: PanelOrb(size: 90, color: tone.from.withValues(alpha: 0.22))),
            // A hairline of light along the top edge, as on glass.
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: panelRadius,
                  border: Border.all(color: const Color(0x24FFFFFF)),
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.center,
                    colors: [Color(0x14FFFFFF), Color(0x00FFFFFF)],
                  ),
                ),
              ),
            ),
            Padding(padding: const EdgeInsets.all(Space.lg), child: child),
          ],
        ),
      ),
    );
  }
}

/// The panel's small capitals: "DIESEL IN STOCK", "THIS MONTH".
class PanelEyebrow extends StatelessWidget {
  const PanelEyebrow(this.text, {super.key, this.faint = false});

  final String text;

  /// A second, quieter heading lower in the panel.
  final bool faint;

  @override
  Widget build(BuildContext context) => Text(
        text.toUpperCase(),
        style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.4,
            color: faint ? PanelInk.faint : PanelInk.soft),
      );
}

/// The panel's one big figure, lit from behind.
class PanelFigure extends StatelessWidget {
  const PanelFigure(this.text, {super.key, this.size = 26, this.danger = false, this.shrink = true});

  final String text;
  final double size;

  /// A figure that is wrong in itself (stock below zero, hours over the limit).
  final bool danger;

  /// A number shrinks to fit its line rather than break; a sentence
  /// ("On site since 09:02") wraps instead.
  final bool shrink;

  @override
  Widget build(BuildContext context) {
    final text = Text(
      this.text,
      style: TextStyle(
        fontSize: size,
        fontWeight: FontWeight.w800,
        color: danger ? PanelInk.danger : PanelInk.ink,
        shadows: [Shadow(color: danger ? const Color(0x99EF4444) : const Color(0x8038BDF8), blurRadius: 12)],
      ),
    );
    if (!shrink) return text;
    return FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: text);
  }
}

/// The one action on a panel, 56dp tall. Its colours are set for the dark
/// panel, disabled included, since the theme's disabled ink is dark in the
/// light theme and would vanish on it.
class PanelButton extends StatelessWidget {
  const PanelButton({super.key, required this.label, required this.icon, required this.onPressed, this.color, this.busy = false});

  final String label;
  final IconData icon;
  final VoidCallback? onPressed;

  /// The button's fill; the theme's primary by default.
  final Color? color;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      height: 56,
      child: FilledButton.icon(
        onPressed: onPressed,
        icon: busy
            ? const SizedBox(width: Sizes.icon, height: Sizes.icon, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
            : Icon(icon),
        label: Text(label),
        style: FilledButton.styleFrom(
          backgroundColor: color ?? theme.colorScheme.primary,
          foregroundColor: Colors.white,
          disabledBackgroundColor: const Color(0x1FFFFFFF),
          disabledForegroundColor: PanelInk.faint,
          textStyle: theme.textTheme.titleMedium,
        ),
      ),
    );
  }
}

/// A sentence on the panel: what the figure means.
class PanelText extends StatelessWidget {
  const PanelText(this.text, {super.key, this.center = false, this.faint = false});

  final String text;
  final bool center;
  final bool faint;

  @override
  Widget build(BuildContext context) => Text(
        keepLastWords(text),
        textAlign: center ? TextAlign.center : TextAlign.start,
        style: TextStyle(
            fontSize: faint ? 12.5 : 13,
            fontWeight: FontWeight.w600,
            color: faint ? PanelInk.faint : PanelInk.soft,
            height: 1.35),
      );
}

/// An icon in a lit circle, as the panel's headings and tiles carry.
class PanelIcon extends StatelessWidget {
  const PanelIcon({super.key, required this.icon, this.tone = PanelInk.sky, this.size = Sizes.iconInline});

  final IconData icon;
  final Color tone;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: tone.withValues(alpha: 0.16),
          boxShadow: [BoxShadow(color: tone.withValues(alpha: 0.35), blurRadius: 12)],
        ),
        child: Icon(icon, size: size, color: tone),
      );
}

/// A pill saying how things stand, with a lit dot in the level's colour. On
/// the panel; [onSurface] for a card in the app's own theme.
class PanelChip extends StatelessWidget {
  const PanelChip({super.key, required this.label, required this.tone, this.onSurface = false});

  final String label;
  final PanelTone tone;
  final bool onSurface;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        borderRadius: Radii.fullAll,
        color: tone.from.withValues(alpha: 0.16),
        border: Border.all(color: tone.to.withValues(alpha: 0.45)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: tone.to,
              boxShadow: [BoxShadow(color: tone.glow, blurRadius: 8, spreadRadius: 1)],
            ),
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: onSurface ? Theme.of(context).colorScheme.onSurface : PanelInk.ink,
                  letterSpacing: 0.2),
            ),
          ),
        ],
      ),
    );
  }
}

/// A frosted tile on the panel: an icon, what it counts, and the count.
class GlassTile extends StatelessWidget {
  const GlassTile({super.key, required this.icon, required this.tone, required this.label, required this.value});

  final IconData icon;
  final Color tone;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: Radii.cardAll,
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Container(
          padding: const EdgeInsets.all(Space.md),
          decoration: BoxDecoration(
            borderRadius: Radii.cardAll,
            border: Border.all(color: const Color(0x1FFFFFFF)),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [const Color(0x1AFFFFFF), tone.withValues(alpha: 0.08)],
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: tone.withValues(alpha: 0.18),
                  boxShadow: [BoxShadow(color: tone.withValues(alpha: 0.35), blurRadius: 12)],
                ),
                child: Icon(icon, size: 16, color: tone),
              ),
              const SizedBox(height: Space.sm),
              Text(label, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: PanelInk.faint)),
              const SizedBox(height: 2),
              Text(value, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: PanelInk.ink)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Tiles two by two, each pair the height of the taller tile. An odd last
/// tile takes the whole row.
class GlassTileGrid extends StatelessWidget {
  const GlassTileGrid({super.key, required this.tiles});

  final List<Widget> tiles;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < tiles.length; i += 2) ...[
          if (i > 0) const SizedBox(height: Space.sm),
          if (i + 1 < tiles.length)
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: tiles[i]),
                  const SizedBox(width: Space.sm),
                  Expanded(child: tiles[i + 1]),
                ],
              ),
            )
          else
            tiles[i],
        ],
      ],
    );
  }
}

/// A bar of a share or a fill, glowing in its colours. On the panel the
/// track is a wash of white; on a card, a wash of the theme's ink.
class GlowBar extends StatelessWidget {
  const GlowBar({
    super.key,
    required this.fraction,
    required this.colors,
    this.onPanel = false,
    this.height = 6,
    this.glow,
  });

  final double fraction;
  final List<Color> colors;
  final bool onPanel;
  final double height;

  /// The glow under the fill; by default the first colour at half strength.
  final Color? glow;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      alignment: Alignment.centerLeft,
      decoration: BoxDecoration(
        borderRadius: Radii.fullAll,
        color: onPanel ? const Color(0x1AFFFFFF) : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.08),
      ),
      child: FractionallySizedBox(
        widthFactor: fraction.clamp(0.0, 1.0),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: Radii.fullAll,
            gradient: LinearGradient(colors: colors),
            boxShadow: [BoxShadow(color: glow ?? colors.first.withValues(alpha: 0.5), blurRadius: onPanel ? 10 : 8)],
          ),
        ),
      ),
    );
  }
}

/// A record as a card: a coloured edge for its kind, the card washed in that
/// colour from the top corner, and a soft glow of it beneath.
class EdgeCard extends StatelessWidget {
  const EdgeCard({super.key, required this.tone, required this.child, this.onTap});

  final EdgeTone tone;
  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = tone.from;
    final body = Padding(padding: const EdgeInsets.fromLTRB(Space.lg, Space.md, Space.md, Space.md), child: child);
    return Container(
      decoration: BoxDecoration(
        borderRadius: Radii.cardAll,
        color: theme.colorScheme.surfaceContainerLow,
        border: Border.all(color: accent.withValues(alpha: 0.28)),
        boxShadow: [BoxShadow(color: accent.withValues(alpha: 0.12), blurRadius: 18, offset: const Offset(0, 8))],
      ),
      child: ClipRRect(
        borderRadius: Radii.cardAll,
        child: Stack(
          children: [
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [accent.withValues(alpha: 0.12), accent.withValues(alpha: 0.0)],
                  ),
                ),
              ),
            ),
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              child: Container(
                width: 4,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [accent, tone.to],
                  ),
                ),
              ),
            ),
            if (onTap == null)
              body
            else
              Material(type: MaterialType.transparency, child: InkWell(onTap: onTap, child: body)),
          ],
        ),
      ),
    );
  }
}

/// A figure as a tinted card: a lit icon badge, what it is, the figure, and
/// a line under it.
class StatCard extends StatelessWidget {
  const StatCard({
    super.key,
    required this.icon,
    required this.tone,
    required this.label,
    required this.value,
    this.sub,
    this.margin = const EdgeInsets.only(top: Space.sm),
  });

  final IconData icon;
  final Color tone;
  final String label;
  final String value;
  final String? sub;
  final EdgeInsetsGeometry margin;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      margin: margin,
      padding: const EdgeInsets.all(Space.md),
      decoration: BoxDecoration(
        borderRadius: Radii.cardAll,
        color: theme.colorScheme.surfaceContainerLow,
        border: Border.all(color: tone.withValues(alpha: 0.25)),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [tone.withValues(alpha: 0.10), tone.withValues(alpha: 0.0)],
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconBadge(icon: icon, tone: tone),
          const SizedBox(width: Space.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: theme.textTheme.labelMedium),
                Text(value, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                if (sub != null) Text(sub!, style: theme.textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A white icon on a lit square of its colour.
class IconBadge extends StatelessWidget {
  const IconBadge({super.key, required this.icon, required this.tone, this.size = 18});

  final IconData icon;
  final Color tone;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          borderRadius: Radii.cardAll,
          gradient: LinearGradient(colors: [tone, Color.lerp(tone, Colors.black, 0.2)!]),
          boxShadow: [BoxShadow(color: tone.withValues(alpha: 0.4), blurRadius: 12, offset: const Offset(0, 4))],
        ),
        child: Icon(icon, size: size, color: Colors.white),
      );
}

/// A note in a tinted box: a warning, a reminder, what a figure leaves out.
/// [tone] comes from the theme's status colours, so it reads in both themes.
class NoteCard extends StatelessWidget {
  const NoteCard({super.key, required this.icon, required this.tone, required this.text});

  final IconData icon;
  final Color tone;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(Space.md),
      decoration: BoxDecoration(
        color: tone.withValues(alpha: 0.10),
        borderRadius: Radii.controlAll,
        border: Border.all(color: tone.withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: Sizes.iconInline, color: tone),
          const SizedBox(width: Space.sm),
          Expanded(child: Text(text, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface))),
        ],
      ),
    );
  }
}

/// A section's heading above its cards.
class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key, this.trailing});

  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final title = Text(text, style: Theme.of(context).textTheme.titleSmall);
    if (trailing == null) return title;
    return Row(children: [Expanded(child: title), trailing!]);
  }
}

/// One count in a [GlassStatRow].
@immutable
class GlassStat {
  const GlassStat(this.label, this.value, {this.tone = PanelInk.ink});

  final String label;
  final String value;

  /// The figure's colour: a count that needs action is lit in its level's colour.
  final Color tone;
}

/// Counts side by side on the panel, as small frosted cells: lighter than
/// [GlassTile], for list screens where the panel must not push the list
/// off the screen. Four to a row on a phone; fewer when the text is large.
class GlassStatRow extends StatelessWidget {
  const GlassStatRow({super.key, required this.stats, this.maxPerRow = 4, this.valueSize = 18});

  final List<GlassStat> stats;

  /// Six facts read better as two rows of three than as four and two.
  final int maxPerRow;

  /// Dates and fractions ("12/03/2027", "4 / 9") take a smaller figure.
  final double valueSize;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final cell = MediaQuery.textScalerOf(context).scale(72);
      final perRow = (constraints.maxWidth / (cell + Space.sm)).floor().clamp(1, maxPerRow.clamp(1, stats.length));
      final rows = <List<GlassStat>>[
        for (var i = 0; i < stats.length; i += perRow) stats.sublist(i, (i + perRow).clamp(0, stats.length)),
      ];
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (n, row) in rows.indexed) ...[
            if (n > 0) const SizedBox(height: Space.sm),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (i, s) in row.indexed) ...[
                    if (i > 0) const SizedBox(width: Space.sm),
                    Expanded(child: _StatCell(stat: s, valueSize: valueSize)),
                  ],
                  // A short last row keeps the cells the width of the rows above.
                  for (var i = row.length; i < perRow; i++) ...[
                    const SizedBox(width: Space.sm),
                    const Expanded(child: SizedBox()),
                  ],
                ],
              ),
            ),
          ],
        ],
      );
    });
  }
}

class _StatCell extends StatelessWidget {
  const _StatCell({required this.stat, required this.valueSize});

  final GlassStat stat;
  final double valueSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: Space.sm, vertical: Space.sm + 2),
      decoration: BoxDecoration(
        borderRadius: Radii.cardAll,
        border: Border.all(color: const Color(0x1FFFFFFF)),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [const Color(0x1AFFFFFF), stat.tone.withValues(alpha: 0.08)],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // A figure never breaks or clips: it shrinks to its cell.
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(stat.value,
                maxLines: 1,
                style: TextStyle(
                    fontSize: valueSize,
                    fontWeight: FontWeight.w800,
                    color: stat.tone,
                    shadows: stat.tone == PanelInk.ink ? null : [Shadow(color: stat.tone.withValues(alpha: 0.5), blurRadius: 10)])),
          ),
          const SizedBox(height: 2),
          Text(stat.label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: PanelInk.faint, height: 1.2)),
        ],
      ),
    );
  }
}
