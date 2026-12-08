import 'package:flutter/material.dart';
import '../../../core/project_info.dart';
import '../../../core/utils/date_formatters.dart';
import '../../../shared/theme/tokens.dart';
import '../../../shared/widgets/instrument.dart';
import '../project_summary_provider.dart';

/// The project banner from the web dashboard, built for a phone.
///
/// It is the app's instrument panel (see shared/widgets/instrument.dart): dark
/// in both themes, as a gauge is, so its ink stays light whichever theme it
/// is painted into.
///
/// Same information architecture, not a copied layout: the web puts work
/// done, time elapsed and the variance in one row because it has 1600px. Here
/// they share a row too, but at three equal thirds so the widest figure
/// ("100.0%") still fits a 320dp screen, and the six-column fact strip below
/// wraps to two rows of three.
///
/// The bar is the point of the card. It fills to work COMPLETED and carries a
/// marker at contract time elapsed, so the gap between them is a shape rather
/// than a subtraction somebody has to perform.
class ProjectHeroCard extends StatelessWidget {
  const ProjectHeroCard({
    super.key,
    required this.summary,
    required this.locationStatus,
    required this.isInsideGeofence,
  });

  final ProjectSummary summary;

  /// Where the worker is standing. Has no web equivalent — it is the one part
  /// of this card that only makes sense on a phone, so it stays.
  final String locationStatus;
  final bool isInsideGeofence;

  /// A percentage, or an em dash. Never a substituted zero.
  static String _pct(double? value) =>
      value == null ? '—' : '${value.toStringAsFixed(1)}%';

  static String _count(int? value) => value == null ? '—' : '$value';

  @override
  Widget build(BuildContext context) {
    final variance = summary.variancePoints;
    final behind = summary.isBehind;
    final (PanelTone tone, String chip) = variance == null
        ? (PanelTone.neutral, 'No programme yet')
        : behind
            ? (variance <= -10 ? PanelTone.low : PanelTone.watch, 'Behind programme')
            : (PanelTone.good, 'On programme');
    final varianceTone = variance == null
        ? PanelInk.soft
        : behind
            ? PanelAccent.amber
            : PanelAccent.green;

    return HeroPanel(
      tone: tone,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: Space.sm,
            runSpacing: Space.sm,
            children: [
              const PanelEyebrow('Active project'),
              PanelChip(label: chip, tone: tone),
            ],
          ),
          const SizedBox(height: Space.sm),
          const Text(
            ProjectInfo.schemeWithCapacity,
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: PanelInk.ink, height: 1.25),
          ),
          const SizedBox(height: Space.xs),
          const PanelText(ProjectInfo.siteLocation, faint: true),
          const SizedBox(height: Space.md),

          // Work / time / variance, as three equal figures.
          GlassStatRow(maxPerRow: 3, stats: [
            GlassStat('Work done', _pct(summary.workDonePct), tone: PanelInk.sky),
            GlassStat('Time elapsed', _pct(summary.timeElapsedPct), tone: PanelInk.soft),
            GlassStat(
              variance == null
                  ? 'Schedule'
                  : behind
                      ? 'Schedule lag'
                      : 'Schedule lead',
              variance == null ? '—' : '${variance > 0 ? '+' : ''}${variance.toStringAsFixed(1)}%',
              tone: varianceTone,
            ),
          ]),

          const SizedBox(height: Space.md),
          _ProgressAgainstProgramme(
            workDonePct: summary.workDonePct,
            timeElapsedPct: summary.timeElapsedPct,
            behind: behind,
          ),
          const SizedBox(height: Space.sm),
          const PanelText('Bar is work completed. Marker is contract time elapsed.', faint: true),

          const SizedBox(height: Space.md),
          const PanelEyebrow('Contract', faint: true),
          const SizedBox(height: Space.sm),
          // Six facts, two rows of three.
          GlassStatRow(maxPerRow: 3, valueSize: 14, stats: [
            GlassStat('Start', DateFormatters.formatIndian(DateTime.tryParse(summary.contractStart ?? ''))),
            GlassStat('End', DateFormatters.formatIndian(DateTime.tryParse(summary.contractEnd ?? ''))),
            GlassStat('Days left', _count(summary.daysRemaining)),
            GlassStat('Milestones', '${_count(summary.milestonesHit)} / ${_count(summary.milestones)}'),
            GlassStat('Critical', _count(summary.criticalTasks),
                tone: (summary.criticalTasks ?? 0) > 0 ? PanelAccent.amber : PanelInk.ink),
            GlassStat('Tasks done', '${_count(summary.completed)} / ${_count(summary.totalTasks)}'),
          ]),

          const SizedBox(height: Space.md),
          Row(
            children: [
              PanelIcon(
                icon: isInsideGeofence ? Icons.verified_rounded : Icons.location_on_outlined,
                tone: isInsideGeofence ? PanelAccent.green : PanelAccent.amber,
              ),
              const SizedBox(width: Space.sm),
              Expanded(
                child: Text(
                  locationStatus,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: isInsideGeofence ? PanelAccent.green : PanelAccent.amber,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Work completed as a filled bar, contract time as a marker over it.
///
/// Animated on width via [TweenAnimationBuilder] rather than an
/// AnimationController: there is nothing to dispose, and the bar is a single
/// short bounded run on data arrival, not a loop.
class _ProgressAgainstProgramme extends StatelessWidget {
  const _ProgressAgainstProgramme({
    required this.workDonePct,
    required this.timeElapsedPct,
    required this.behind,
  });

  final double? workDonePct;
  final double? timeElapsedPct;
  final bool behind;

  static double _clamp(double v) => v.isFinite ? v.clamp(0, 100) / 100 : 0;

  @override
  Widget build(BuildContext context) {
    final work = workDonePct == null ? 0.0 : _clamp(workDonePct!);
    final time = timeElapsedPct == null ? null : _clamp(timeElapsedPct!);

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        return SizedBox(
          height: 12,
          child: Stack(
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  height: 10,
                  decoration: const BoxDecoration(
                    color: Color(0x1AFFFFFF),
                    borderRadius: Radii.fullAll,
                  ),
                ),
              ),
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: work),
                duration: const Duration(milliseconds: 700),
                curve: Curves.easeOutCubic,
                builder: (context, value, _) => Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    height: 10,
                    width: width * value,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: behind
                            ? [PanelTone.watch.from, PanelTone.low.from]
                            : [PanelTone.info.to, PanelTone.good.to],
                      ),
                      borderRadius: Radii.fullAll,
                      boxShadow: [
                        BoxShadow(color: behind ? PanelTone.watch.glow : PanelTone.good.glow, blurRadius: 10),
                      ],
                    ),
                  ),
                ),
              ),
              if (time != null)
                Positioned(
                  left: (width * time).clamp(0.0, width - 2),
                  top: 0,
                  bottom: 0,
                  child: Container(
                    width: 2,
                    decoration: const BoxDecoration(
                      color: PanelInk.ink,
                      boxShadow: [BoxShadow(color: Color(0xCCFFFFFF), blurRadius: 6)],
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
