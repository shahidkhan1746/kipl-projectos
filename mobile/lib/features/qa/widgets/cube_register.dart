import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/auth_provider.dart';
import '../../../core/utils/date_formatters.dart';
import '../../../shared/theme/status_colors.dart';
import '../../../shared/theme/tokens.dart';
import '../../../shared/widgets/instrument.dart';
import '../../../shared/widgets/kipl_text_field.dart';
import '../../../shared/widgets/state_views.dart';
import '../../../shared/widgets/status_pill.dart';
import '../../../shared/widgets/zone_dial.dart';
import '../cube_contract.dart';
import '../qa_provider.dart';

DateTime _today() {
  final n = clock.now();
  return DateTime(n.year, n.month, n.day);
}

String _mpa(double v) => '${v.toStringAsFixed(1)} MPa';

String _fck(double v) => v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(1);

/// What the engineer does with this set today, in words.
String cubeStageLabel(CubeTest c, DateTime today) {
  final late = c.overdueDays(today);
  return switch (c.stage) {
    CubeStage.cast => 'Curing',
    CubeStage.sevenDue => late > 0 ? '7-day break overdue $late d' : '7-day break due',
    CubeStage.sevenTested => '7-day done',
    CubeStage.twentyEightDue => late > 0 ? '28-day break overdue $late d' : '28-day break due',
    // Only from a server too old to send IS 456 acceptance: the set's own
    // mean against fck, which is not an IS 456 test, so not "passed".
    CubeStage.passed => 'Met fck',
    CubeStage.failed => 'Below fck',
  };
}

String _mean(double v) => '${v.toStringAsFixed(2)} MPa';

/// Ascending numbers as runs, in words: [1, 2, 3, 5, 7, 8] → '1 to 3, 5, 7 and 8'.
String numberRuns(List<int> numbers) {
  final runs = <String>[];
  for (var i = 0; i < numbers.length;) {
    var j = i;
    while (j + 1 < numbers.length && numbers[j + 1] == numbers[j] + 1) {
      j++;
    }
    runs.add(j - i >= 2 ? '${numbers[i]} to ${numbers[j]}' : j > i ? '${numbers[i]}, ${numbers[j]}' : '${numbers[i]}');
    i = j + 1;
  }
  final flat = runs.join(', ');
  final last = flat.lastIndexOf(', ');
  return last < 0 ? flat : '${flat.substring(0, last)} and ${flat.substring(last + 2)}';
}

/// IS 456's verdict on a crushed set, in words.
String acceptanceLabel(SampleAcceptance a, {double? individualMin}) => switch (a.status) {
      AcceptanceStatus.complies => 'Complies',
      AcceptanceStatus.groupFails => 'Group ${a.group} fails',
      AcceptanceStatus.belowIndividual =>
        individualMin != null ? 'Below ${_fck(individualMin)} MPa' : 'Below the minimum',
      AcceptanceStatus.pending => 'Group ${a.group}: ${a.groupFilled} of 4',
      AcceptanceStatus.invalid => 'Invalid sample',
      AcceptanceStatus.incomplete => 'Fewer than 3 cubes',
    };

StatusPillType acceptancePill(AcceptanceStatus s) => switch (s) {
      AcceptanceStatus.complies => StatusPillType.success,
      AcceptanceStatus.groupFails || AcceptanceStatus.belowIndividual => StatusPillType.error,
      AcceptanceStatus.pending => StatusPillType.info,
      AcceptanceStatus.invalid || AcceptanceStatus.incomplete => StatusPillType.warning,
    };

EdgeTone _acceptanceEdge(AcceptanceStatus s) => switch (s) {
      AcceptanceStatus.complies => EdgeTone.green,
      AcceptanceStatus.groupFails || AcceptanceStatus.belowIndividual => EdgeTone.red,
      AcceptanceStatus.pending => EdgeTone.blue,
      AcceptanceStatus.invalid || AcceptanceStatus.incomplete => EdgeTone.amber,
    };

/// What IS 456 makes of this one result, in a sentence, with its numbers.
String acceptanceNote(SampleAcceptance a, GradeAcceptance? g, String grade) {
  final need = g == null ? '' : ' against ${_fck(g.groupMinMean)} needed';
  final floor = g == null ? '' : ' This result clears the ${_fck(g.individualMin)} MPa minimum for any single $grade result.';
  return switch (a.status) {
    AcceptanceStatus.complies =>
      'Complies with IS 456: group ${a.group} averaged ${_mean(a.groupMean ?? 0)}$need.$floor',
    AcceptanceStatus.groupFails =>
      'Group ${a.group} averaged ${_mean(a.groupMean ?? 0)}$need, so the concrete its four results '
          'represent does not comply with IS 456 (cl. 16.1).',
    AcceptanceStatus.belowIndividual =>
      '${_mean(a.result ?? 0)} is under the ${g == null ? 'minimum' : '${_fck(g.individualMin)} MPa'} IS 456 allows '
          'for any single $grade result, so the batch it came from does not comply (Table 11).',
    AcceptanceStatus.pending =>
      'Group ${a.group} has ${a.groupFilled} of its 4 results, ${_mean(a.groupMean ?? 0)} so far$need.$floor',
    AcceptanceStatus.invalid =>
      'A cube is more than 15% off the mean of the three, so IS 456 cl. 15.4 makes this sample invalid. '
          'It counts toward no group.',
    AcceptanceStatus.incomplete =>
      'Fewer than three cubes were crushed, so this is not a test result under IS 456 cl. 15.4.',
  };
}

/// Due breaks first, most overdue first; then sets at risk; then the rest,
/// newest cast first, as the server sends them.
List<CubeTest> cubeWorkOrder(List<CubeTest> cubes, DateTime today) {
  int rank(CubeTest c) => c.breakDue != null ? 0 : (c.atRisk ? 1 : 2);
  final indexed = cubes.asMap().entries.toList()
    ..sort((a, b) {
      final r = rank(a.value).compareTo(rank(b.value));
      if (r != 0) return r;
      if (rank(a.value) == 0) {
        final o = b.value.overdueDays(today).compareTo(a.value.overdueDays(today));
        if (o != 0) return o;
      }
      return a.key.compareTo(b.key);
    });
  return [for (final e in indexed) e.value];
}

/// The concrete cube register: what to crush today, and how each set did.
///
/// The website had this; the app did not, so the cubes cast on site and
/// crushed at the site lab were written on paper and typed in later — or not.
class CubeRegister extends ConsumerWidget {
  const CubeRegister({super.key, required this.canManage});

  final bool canManage;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(qaProvider);
    final notifier = ref.read(qaProvider.notifier);
    final today = _today();

    Widget body;
    if (state.isLoading && state.cubes.isEmpty) {
      body = const LoadingState(message: 'Loading the cube register…');
    } else if (state.cubes.isEmpty) {
      body = RefreshIndicator(
        onRefresh: notifier.fetchCubeTests,
        child: LayoutBuilder(
          builder: (context, constraints) => ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              if (state.cubesError != null) InlineErrorBanner(message: state.cubesError!, onRetry: notifier.fetchCubeTests),
              ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight - (state.cubesError != null ? 64 : 0)),
                child: EmptyState(
                  icon: Icons.science_outlined,
                  title: 'No cubes cast yet',
                  message: 'Each set of cubes from a pour is recorded here, then its '
                      '7-day and 28-day breaks as they fall due.',
                  actionLabel: canManage ? 'Record cubes cast' : null,
                  onAction: canManage ? () => showCastCubesSheet(context) : null,
                ),
              ),
            ],
          ),
        ),
      );
    } else {
      final ordered = cubeWorkOrder(state.cubes, today);
      body = RefreshIndicator(
        onRefresh: notifier.fetchCubeTests,
        child: ListView.builder(
          padding: const EdgeInsets.fromLTRB(Space.gutter, Space.lg, Space.gutter, 96),
          itemCount: ordered.length + 1,
          itemBuilder: (context, i) {
            if (i == 0) {
              return Padding(
                padding: const EdgeInsets.only(bottom: Space.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (state.cubesError != null) ...[
                      InlineErrorBanner(message: state.cubesError!, onRetry: notifier.fetchCubeTests),
                      const SizedBox(height: Space.sm),
                    ],
                    CubePanel(cubes: state.cubes, acceptance: state.cubeAcceptance, today: today, ctm: state.labCtm),
                    for (final g in state.cubeAcceptance) ...[
                      const SizedBox(height: Space.sm),
                      GradeAcceptanceCard(grade: g, cubes: state.cubes),
                    ],
                  ],
                ),
              );
            }
            final cube = ordered[i - 1];
            return Padding(
              padding: const EdgeInsets.only(bottom: Space.sm),
              child: CubeRow(
                cube: cube,
                today: today,
                individualMin: state.cubeAcceptance.where((g) => g.grade == cube.grade).firstOrNull?.individualMin,
                onTap: () => showCubeSheet(context, cube.id),
              ),
            );
          },
        ),
      );
    }

    if (!canManage) return body;
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: body,
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'castCubes',
        icon: const Icon(Icons.add),
        label: const Text('Cubes cast'),
        onPressed: () => showCastCubesSheet(context),
      ),
    );
  }
}

/// The register at a glance: breaks due, sets at risk, and how the concrete
/// stands under IS 456.
class CubePanel extends StatelessWidget {
  const CubePanel({super.key, required this.cubes, required this.acceptance, required this.today, this.ctm});

  final List<CubeTest> cubes;
  final List<GradeAcceptance> acceptance;
  final DateTime today;

  /// The site lab's CTM; null when none is recorded.
  final LabCtm? ctm;

  @override
  Widget build(BuildContext context) {
    final due7 = cubes.where((c) => c.stage == CubeStage.sevenDue).length;
    final due28 = cubes.where((c) => c.stage == CubeStage.twentyEightDue).length;
    final due = due7 + due28;
    final overdue = cubes.where((c) => c.overdueDays(today) > 0).length;
    final atRisk = cubes.where((c) => c.atRisk).length;
    final failures = acceptance.fold(0, (n, g) => n + g.failures);
    final groups = acceptance.expand((g) => g.groups).where((g) => g.complete).toList();
    final groupsMet = groups.where((g) => g.complies == true).length;

    final (PanelTone tone, String chip) = overdue > 0
        ? (PanelTone.low, '$overdue overdue')
        : failures > 0
            ? (PanelTone.low, failures == 1 ? '1 fails IS 456' : '$failures fail IS 456')
            : due > 0
                ? (PanelTone.watch, '$due due')
                : atRisk > 0
                    ? (PanelTone.watch, '$atRisk at risk')
                    : (PanelTone.good, 'On track');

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
              const PanelEyebrow('Concrete cubes'),
              PanelChip(label: chip, tone: tone),
            ],
          ),
          const SizedBox(height: Space.sm),
          PanelFigure(due == 0 ? 'No breaks due' : (due == 1 ? '1 break due' : '$due breaks due')),
          const SizedBox(height: Space.xs),
          PanelText(
            keepLastWords(groups.isEmpty
                ? '${cubes.length} ${cubes.length == 1 ? 'set' : 'sets'} in the register. IS 456 judges results '
                    'in groups of four; none is complete yet.'
                : '$groupsMet of ${groups.length} ${groups.length == 1 ? 'group' : 'groups'} of four meet IS 456.'),
            faint: true,
          ),
          if (groups.isNotEmpty) ...[
            const SizedBox(height: Space.sm),
            GlowBar(
              fraction: groupsMet / groups.length,
              colors: [PanelTone.good.from, PanelTone.good.to],
              glow: PanelTone.good.glow,
              onPanel: true,
              height: 8,
            ),
          ],
          const SizedBox(height: Space.md),
          // A strength dial per grade the project pours, as on the website.
          Row(
            children: [
              for (final g in cubeGrades)
                Expanded(child: Center(child: _StrengthDial(meter: StrengthMeter.of(g, acceptance.where((a) => a.grade == g).firstOrNull)))),
            ],
          ),
          const SizedBox(height: Space.sm),
          _CtmLine(ctm: ctm, unverified: cubes.fold(0, (n, c) => n + (calibrationProblem(c.ctm7d) != null ? 1 : 0) + (calibrationProblem(c.ctm28d) != null ? 1 : 0))),
          const SizedBox(height: Space.md),
          GlassStatRow(stats: [
            GlassStat('7-day due', '$due7', tone: due7 > 0 ? PanelAccent.amber : PanelInk.ink),
            GlassStat('28-day due', '$due28', tone: due28 > 0 ? PanelAccent.amber : PanelInk.ink),
            GlassStat('At risk', '$atRisk', tone: atRisk > 0 ? PanelAccent.red : PanelInk.ink),
            GlassStat('IS 456 fails', '$failures', tone: failures > 0 ? PanelAccent.red : PanelInk.ink),
          ]),
        ],
      ),
    );
  }
}

/// A grade's latest IS 456 group against its two limits.
class _StrengthDial extends StatelessWidget {
  const _StrengthDial({required this.meter});

  final StrengthMeter meter;

  @override
  Widget build(BuildContext context) {
    final m = meter;
    final tone = switch (m.level) {
      'good' => PanelTone.good,
      'watch' => PanelTone.watch,
      'low' => PanelTone.low,
      _ => PanelTone.neutral,
    };
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        PanelEyebrow('${m.grade} · ≥ ${_fck(m.groupMin)}'),
        ZoneDial(
          width: 156,
          fraction: m.mean == null ? 0 : m.at(m.mean!),
          zones: [
            (0.0, m.at(m.individualMin), const Color(0x52EF4444)),
            (m.at(m.individualMin), m.at(m.groupMin), const Color(0x52F59E0B)),
            (m.at(m.groupMin), 1.0, const Color(0x4710B981)),
          ],
          tone: tone,
          labels: [for (final v in [m.min, m.fck, m.max]) (m.at(v), _fck(v))],
          reading: m.mean == null ? '—' : m.mean!.toStringAsFixed(2),
          caption: m.mean == null ? 'no 28-day results' : 'group ${m.group}, ${m.filled} of 4',
          semantics: m.mean == null
              ? '${m.grade}: no 28-day results yet'
              : '${m.grade}: group ${m.group} mean ${m.mean!.toStringAsFixed(2)} against ${_fck(m.groupMin)} required',
        ),
      ],
    );
  }
}

/// The CTM's calibration in a line, and the breaks it does not cover.
class _CtmLine extends StatelessWidget {
  const _CtmLine({required this.ctm, required this.unverified});

  final LabCtm? ctm;
  final int unverified;

  @override
  Widget build(BuildContext context) {
    final c = ctm;
    final tone = c == null || c.level == 'none' || c.level == 'expired'
        ? PanelTone.low
        : c.level == 'due'
            ? PanelTone.watch
            : PanelTone.good;
    final text = c == null ? 'CTM not in the lab register' : 'CTM: ${c.statusText}';
    return Wrap(
      spacing: Space.sm,
      runSpacing: Space.xs,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        PanelChip(label: text, tone: tone),
        if (unverified > 0)
          PanelText(unverified == 1 ? '1 break not on a calibrated CTM' : '$unverified breaks not on a calibrated CTM', faint: true),
      ],
    );
  }
}

/// One grade under IS 456: what its groups of four must reach, what each did,
/// and what the code asks next when one falls short.
class GradeAcceptanceCard extends StatelessWidget {
  const GradeAcceptanceCard({super.key, required this.grade, required this.cubes});

  final GradeAcceptance grade;
  final List<CubeTest> cubes;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final status = context.status;
    final g = grade;
    String code(String id) => cubes.where((c) => c.id == id).firstOrNull?.sampleCode ?? id;
    final filling = g.groups.any((x) => !x.complete);
    final (String verdict, StatusPillType pill, EdgeTone edge) = switch (g.verdict) {
      'fails' => ('Does not comply', StatusPillType.error, EdgeTone.red),
      // Its last group still filling: complies as far as it has been judged.
      'complies' => (filling ? 'Complies so far' : 'Complies', StatusPillType.success, EdgeTone.green),
      _ => ('Awaiting 4 results', StatusPillType.info, EdgeTone.slate),
    };
    // Every failed group, and the latest two; the rest summed up, so a long
    // register does not bury the one group that matters.
    final shown = <GroupAcceptance>[
      for (var i = 0; i < g.groups.length; i++)
        if (g.groups[i].complies == false || i >= g.groups.length - 2) g.groups[i],
    ];
    // Named from the groups actually left out (each met its mean), not
    // counted from 1: a failed group shown above may sit between them.
    final omitted = [for (final gr in g.groups) if (!shown.contains(gr)) gr.number];

    return EdgeCard(
      tone: edge,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: Space.sm,
            runSpacing: Space.xs,
            children: [
              Text('${g.grade} · IS 456 acceptance', style: theme.textTheme.titleSmall),
              StatusPill(label: verdict, type: pill),
            ],
          ),
          const SizedBox(height: Space.xs),
          Text(
            'Each group of four 28-day results must average ${_fck(g.groupMinMean)} MPa or more, '
            'and no result may be under ${_fck(g.individualMin)}.',
            style: theme.textTheme.bodySmall,
          ),
          Text(
            g.sigmaEstablished
                ? 'σ ${g.sigma.toStringAsFixed(2)} from this grade\'s ${g.results} results.'
                : 'σ ${g.sigma.toStringAsFixed(1)} assumed (Table 8) until 30 results; ${g.results} so far.',
            style: theme.textTheme.labelSmall,
          ),
          const SizedBox(height: Space.sm),
          if (omitted.isNotEmpty)
            Text(
              omitted.length == 1
                  ? 'Group ${omitted.single} met the mean.'
                  : 'Groups ${numberRuns(omitted)} met the mean.',
              style: theme.textTheme.labelMedium?.copyWith(color: status.success),
            ),
          for (final gr in shown)
            Text(
              gr.complete
                  ? 'Group ${gr.number} (${gr.sampleIds.map(code).join(', ')}): ${_mean(gr.mean)}, '
                      '${gr.complies == true ? 'meets' : 'misses'} ${_fck(g.groupMinMean)}'
                  : 'Group ${gr.number}: ${gr.sampleIds.length} of 4, ${_mean(gr.mean)} so far',
              style: theme.textTheme.labelMedium?.copyWith(
                color: gr.complies == false
                    ? status.danger
                    : gr.complies == true
                        ? status.success
                        : null,
                fontWeight: gr.complies == false ? FontWeight.w600 : null,
              ),
            ),
          if (g.belowIndividual > 0)
            Text(
              g.belowIndividual == 1
                  ? '1 result under ${_fck(g.individualMin)} MPa'
                  : '${g.belowIndividual} results under ${_fck(g.individualMin)} MPa',
              style: theme.textTheme.labelMedium?.copyWith(color: status.danger, fontWeight: FontWeight.w600),
            ),
          if (g.invalid > 0 || g.incomplete > 0)
            Text(
              [
                if (g.invalid > 0) '${g.invalid} invalid (a cube 15% off the mean)',
                if (g.incomplete > 0) '${g.incomplete} with fewer than 3 cubes',
              ].join(' · '),
              style: theme.textTheme.labelMedium?.copyWith(color: status.warning),
            ),
          if (g.verdict == 'fails') ...[
            const SizedBox(height: Space.sm),
            Text(
              'IS 456 16.4: the members this concrete went into have to be checked for structural '
              'adequacy (cores or a load test, cl. 17).',
              style: theme.textTheme.bodySmall?.copyWith(color: status.danger),
            ),
          ],
        ],
      ),
    );
  }
}

class CubeRow extends StatelessWidget {
  const CubeRow({super.key, required this.cube, required this.today, this.individualMin, this.onTap});

  final CubeTest cube;
  final DateTime today;

  /// Its grade's IS 456 minimum for a single result, for the badge.
  final double? individualMin;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final status = context.status;
    final c = cube;
    final late = c.overdueDays(today);

    final a = c.acceptance;
    final edge = a != null ? _acceptanceEdge(a.status) : switch (c.stage) {
      CubeStage.failed => EdgeTone.red,
      CubeStage.passed => EdgeTone.green,
      CubeStage.sevenDue || CubeStage.twentyEightDue => late > 0 ? EdgeTone.red : EdgeTone.amber,
      _ => c.atRisk ? EdgeTone.amber : EdgeTone.blue,
    };
    final pill = a != null ? acceptancePill(a.status) : switch (c.stage) {
      CubeStage.failed => StatusPillType.error,
      CubeStage.passed => StatusPillType.success,
      CubeStage.sevenDue || CubeStage.twentyEightDue => late > 0 ? StatusPillType.error : StatusPillType.warning,
      _ => StatusPillType.info,
    };
    final next = c.nextBreakDate;
    final where = [c.structureElement, c.pourLocation].where((s) => s.isNotEmpty).join(' · ');

    return EdgeCard(
      tone: edge,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // A Wrap, not a Row: "7-day break overdue 12 d" beside a long
          // sample number squeezed the number onto three lines.
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: Space.sm,
            runSpacing: Space.xs,
            children: [
              Text(c.title, style: theme.textTheme.titleSmall),
              StatusPill(
                label: a != null ? acceptanceLabel(a, individualMin: individualMin) : cubeStageLabel(c, today),
                type: pill,
              ),
            ],
          ),
          if (where.isNotEmpty) ...[
            const SizedBox(height: Space.xs),
            Text(where, maxLines: 2, overflow: TextOverflow.ellipsis, style: theme.textTheme.bodySmall),
          ],
          const SizedBox(height: Space.sm),
          Wrap(
            spacing: Space.md,
            runSpacing: Space.xs,
            children: [
              Text('Cast ${DateFormatters.shortDate.format(c.castDate)}', style: theme.textTheme.labelMedium),
              if (c.avg7dMpa != null) Text('7-day ${_mpa(c.avg7dMpa!)}', style: theme.textTheme.labelMedium),
              if (c.avg28dMpa != null)
                Text(
                  '28-day ${_mpa(c.avg28dMpa!)} of ${_fck(c.fckMpa)}',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: a == null
                        ? (c.stage == CubeStage.failed ? status.danger : status.success)
                        : a.failing
                            ? status.danger
                            : (a.status == AcceptanceStatus.invalid || a.status == AcceptanceStatus.incomplete)
                                ? status.warning
                                : status.success,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              if (next != null && c.breakDue == null)
                Text(
                  '${c.stage == CubeStage.cast ? '7-day' : '28-day'} on ${DateFormatters.shortDate.format(next)}',
                  style: theme.textTheme.labelMedium,
                ),
            ],
          ),
          if (c.atRisk && c.predicted28dMpa != null) ...[
            const SizedBox(height: Space.xs),
            Text(
              'At risk: projects ${_mpa(c.predicted28dMpa!)} at 28 days, under ${_fck(c.fckMpa)}.',
              style: theme.textTheme.labelMedium?.copyWith(color: status.danger),
            ),
          ],
        ],
      ),
    );
  }
}

// ───────────────────────────────────────────────────────────── one set

Future<void> showCubeSheet(BuildContext context, String cubeId) => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => CubeSheet(cubeId: cubeId),
    );

/// One set of cubes: what was poured, each break's loads and strengths, and
/// when a break is due, the form to record it.
class CubeSheet extends ConsumerStatefulWidget {
  const CubeSheet({super.key, required this.cubeId});

  final String cubeId;

  @override
  ConsumerState<CubeSheet> createState() => _CubeSheetState();
}

class _CubeSheetState extends ConsumerState<CubeSheet> {
  final _formKey = GlobalKey<FormState>();
  final _loads = [TextEditingController(), TextEditingController(), TextEditingController()];

  /// Each cube weighed before it is crushed, as the register has it.
  final _weights = [TextEditingController(), TextEditingController(), TextEditingController()];
  bool _signedKipl = false;
  bool _signedUeed = false;
  final _technician = TextEditingController();
  final _remarks = TextEditingController();
  DateTime _breakDate = _today();
  String? _error;

  /// After the first save, fields re-check as they are corrected, so a fixed
  /// load does not keep the error it had.
  bool _tried = false;

  @override
  void initState() {
    super.initState();
    _technician.text = ref.read(currentUserProvider)?.name ?? '';
  }

  @override
  void dispose() {
    for (final c in [..._loads, ..._weights, _technician, _remarks]) {
      c.dispose();
    }
    super.dispose();
  }

  /// A load in kN, or why it is not one.
  String? _checkLoad(String? v) {
    final t = v?.trim() ?? '';
    if (t.isEmpty) return null;
    final n = double.tryParse(t);
    if (n == null || n <= 0) return 'A number, in kN';
    // A 150 mm M25 cube breaks near 560 kN; 27 is a strength typed as a load.
    if (n < 50) return 'That reads like MPa; enter the load in kN';
    if (n > 2250) return 'Over 100 MPa; check the reading';
    return null;
  }

  /// A weight in grams (or kg), or why it is not one.
  String? _checkWeight(String? v) => parseWeight(v ?? '').error;

  String? _densityOf(String typed) {
    final g = parseWeight(typed).grams;
    return g == null ? null : '= ${cubeDensityGcc(g)!.toStringAsFixed(3)} g/cm³';
  }

  Future<void> _save(CubeTest cube, String age) async {
    setState(() => _tried = true);
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final loads = breakLoads([for (final c in _loads) c.text]);
    // Three, as on the website: a result from one or two cubes would sit in
    // the register looking like a full set.
    if (loads.length != 3) {
      setState(() => _error = 'Enter all three crushing loads. IS 456 tests three cubes at each age.');
      return;
    }
    setState(() => _error = null);
    final why = await ref.read(qaProvider.notifier).recordCubeBreak(
          cube.id,
          age,
          cubeBreakPayload(
            age: age,
            loadsKn: loads,
            breakDate: DateFormatters.toApiDate(_breakDate),
            technicianName: _technician.text,
            remarks: _remarks.text,
            // All three loads are in, so weight i is cube i's.
            weightsG: [for (final c in _weights) parseWeight(c.text).grams],
            signedKipl: _signedKipl,
            signedUeed: _signedUeed,
          ),
        );
    if (!mounted) return;
    if (why == null) {
      Navigator.pop(context);
    } else {
      setState(() => _error = why);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final status = context.status;
    final state = ref.watch(qaProvider);
    final canManage = ref.watch(currentUserProvider)?.canManageQuality == true;
    final cube = state.cubes.where((c) => c.id == widget.cubeId).firstOrNull;
    if (cube == null) {
      return const SizedBox(height: 200, child: Center(child: Text('This cube set is no longer in the register.')));
    }
    final today = _today();
    final age = cube.breakDue;
    final facts = [
      if (cube.structureElement.isNotEmpty) cube.structureElement,
      if (cube.pourLocation.isNotEmpty) cube.pourLocation,
    ].join(' · ');
    final mix = [
      if (cube.cementType != null) cubeCementTypes[cube.cementType] ?? cube.cementType!,
      if (cube.slumpMm != null) 'slump ${cube.slumpMm!.toStringAsFixed(0)} mm',
      if (cube.waterCementRatio != null) 'w/c ${cube.waterCementRatio!.toStringAsFixed(2)}',
    ].join(' · ');

    return Form(
      key: _formKey,
      autovalidateMode: _tried ? AutovalidateMode.onUserInteraction : AutovalidateMode.disabled,
      child: ListView(
        shrinkWrap: true,
        padding: EdgeInsets.fromLTRB(Space.xl, Space.sm, Space.xl, Space.xl + MediaQuery.viewInsetsOf(context).bottom),
        children: [
          Row(
            children: [
              Expanded(child: Text(cube.title, style: theme.textTheme.titleMedium)),
              StatusPill(
                label: cubeStageLabel(cube, today),
                type: switch (cube.stage) {
                  CubeStage.passed => StatusPillType.success,
                  CubeStage.failed => StatusPillType.error,
                  _ when age != null => cube.overdueDays(today) > 0 ? StatusPillType.error : StatusPillType.warning,
                  _ => StatusPillType.info,
                },
              ),
            ],
          ),
          if (facts.isNotEmpty) ...[
            const SizedBox(height: Space.xs),
            Text(facts, style: theme.textTheme.bodySmall),
          ],
          const SizedBox(height: Space.xs),
          Text(
            'Cast ${DateFormatters.shortDate.format(cube.castDate)}. '
            'Must reach ${_fck(cube.fckMpa)} MPa at 28 days.',
            style: theme.textTheme.bodySmall,
          ),
          if (mix.isNotEmpty) Text(mix, style: theme.textTheme.bodySmall),
          const SizedBox(height: Space.lg),
          _BreakResult(
            title: '7-day break',
            due: cube.test7dDate,
            done: cube.break7dDate,
            loads: cube.loads7d,
            lines: cube.lines7d,
            calibration: calibrationProblem(cube.ctm7d),
            mean: cube.avg7dMpa,
            signatures: _Signatures(cube: cube, age: '7d', canSign: canManage),
            footer: cube.predicted28dMpa == null
                ? null
                : 'Projects ${_mpa(cube.predicted28dMpa!)} at 28 days'
                    '${cube.atRisk ? ', under ${_fck(cube.fckMpa)}' : ''}.',
            footerDanger: cube.atRisk,
          ),
          const SizedBox(height: Space.sm),
          _BreakResult(
            title: '28-day break',
            due: cube.test28dDate,
            done: cube.break28dDate,
            loads: cube.loads28d,
            lines: cube.lines28d,
            calibration: calibrationProblem(cube.ctm28d),
            mean: cube.avg28dMpa,
            signatures: _Signatures(cube: cube, age: '28d', canSign: canManage),
            footer: cube.acceptance != null
                ? acceptanceNote(cube.acceptance!, state.cubeAcceptance.where((g) => g.grade == cube.grade).firstOrNull, cube.grade)
                : cube.avg28dMpa == null
                    ? null
                    : cube.stage == CubeStage.passed
                        ? 'Mean reached fck. IS 456 judges it in a group of four.'
                        : 'Mean below fck. IS 456 judges it in a group of four.',
            footerDanger: cube.acceptance?.failing ?? cube.stage == CubeStage.failed,
          ),
          if (age != null && canManage) ...[
            const SizedBox(height: Space.xl),
            SectionLabel(age == '7d' ? 'Record the 7-day break' : 'Record the 28-day break'),
            const SizedBox(height: Space.sm),
            OutlinedButton.icon(
              onPressed: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _breakDate,
                  firstDate: cube.castDate,
                  lastDate: today,
                );
                if (picked != null) setState(() => _breakDate = picked);
              },
              icon: const Icon(Icons.event),
              label: Text('Crushed on ${DateFormatters.shortDate.format(_breakDate)}'),
            ),
            const SizedBox(height: Space.md),
            for (var i = 0; i < 3; i++) ...[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: KiplTextField(
                      key: ValueKey('load$i'),
                      controller: _loads[i],
                      label: 'Cube ${i + 1} load (kN)',
                      hint: 'e.g. 585',
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      helper: _strengthOf(_loads[i].text),
                      validator: _checkLoad,
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  const SizedBox(width: Space.sm),
                  Expanded(
                    child: KiplTextField(
                      key: ValueKey('weight$i'),
                      controller: _weights[i],
                      label: 'Weight (g)',
                      hint: 'e.g. 8240',
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      helper: _densityOf(_weights[i].text),
                      validator: _checkWeight,
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: Space.sm),
            ],
            Text('Weigh each cube before it is crushed: grams as the register writes them, or kg.',
                style: theme.textTheme.bodySmall),
            const SizedBox(height: Space.sm),
            _LiveVerdict(cube: cube, age: age, typed: [for (final c in _loads) c.text]),
            const SizedBox(height: Space.sm),
            CheckboxListTile(
              key: const ValueKey('signKipl'),
              value: _signedKipl,
              onChanged: (v) => setState(() => _signedKipl = v ?? false),
              title: const Text('Signed by KIPL in the register'),
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              dense: true,
            ),
            CheckboxListTile(
              key: const ValueKey('signUeed'),
              value: _signedUeed,
              onChanged: (v) => setState(() => _signedUeed = v ?? false),
              title: const Text('Countersigned by UEED'),
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              dense: true,
            ),
            const SizedBox(height: Space.md),
            KiplTextField(controller: _technician, label: 'Tested by', textCapitalization: TextCapitalization.words),
            const SizedBox(height: Space.sm),
            KiplTextField(
              controller: _remarks,
              label: 'Remarks (optional)',
              hint: 'e.g. Cube 2 showed a non-standard failure',
              maxLines: 2,
              textCapitalization: TextCapitalization.sentences,
            ),
            const SizedBox(height: Space.lg),
            SizedBox(
              height: Sizes.control,
              child: FilledButton.icon(
                key: const ValueKey('saveBreak'),
                onPressed: state.isSubmitting ? null : () => _save(cube, age),
                icon: const Icon(Icons.save_outlined),
                label: Text(age == '7d' ? 'Record 7-day break' : 'Record 28-day break'),
              ),
            ),
          ],
          if (_error != null) ...[
            const SizedBox(height: Space.md),
            Text(_error!, style: theme.textTheme.bodySmall?.copyWith(color: status.danger)),
          ],
        ],
      ),
    );
  }

  String? _strengthOf(String typed) {
    final n = double.tryParse(typed.trim());
    if (n == null || n < 50 || n > 2250) return null;
    return '= ${_mpa(strengthMpa(n))}';
  }
}

/// The mean of what has been typed so far, against the grade, and whether one
/// cube is far enough off the others to put the set in doubt.
class _LiveVerdict extends StatelessWidget {
  const _LiveVerdict({required this.cube, required this.age, required this.typed});

  final CubeTest cube;
  final String age;
  final List<String> typed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final status = context.status;
    final loads = breakLoads(typed).where((l) => l >= 50 && l <= 2250).toList();
    if (loads.isEmpty) return const SizedBox.shrink();
    final strengths = loads.map(strengthMpa).toList();
    final mean = strengths.reduce((a, b) => a + b) / strengths.length;
    final meets = mean >= cube.fckMpa;
    final children = <Widget>[
      Text(
        age == '28d'
            ? (meets
                ? 'Mean ${_mpa(mean)}: meets ${cube.grade} (${_fck(cube.fckMpa)} MPa).'
                : 'Mean ${_mpa(mean)}: below ${cube.grade} (${_fck(cube.fckMpa)} MPa).')
            : 'Mean ${_mpa(mean)} at 7 days. The 28-day strength is projected from it when saved.',
        style: theme.textTheme.bodyMedium?.copyWith(
          fontWeight: FontWeight.w600,
          color: age == '28d' ? (meets ? status.success : status.danger) : null,
        ),
      ),
    ];
    if (hasOutlier(strengths)) {
      children.addAll([
        const SizedBox(height: Space.sm),
        NoteCard(
          icon: Icons.warning_amber_rounded,
          tone: status.warning,
          text: 'One cube is more than 15% off the mean of the three. IS 456 does not '
              'accept a set on an outlier; check that specimen before saving.',
        ),
      ]);
    } else if (loads.length < 3) {
      children.addAll([
        const SizedBox(height: Space.xs),
        Text('All three are needed to save: IS 456 tests three cubes at each age.',
            style: theme.textTheme.bodySmall),
      ]);
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: children);
  }
}

class _BreakResult extends StatelessWidget {
  const _BreakResult({
    required this.title,
    required this.due,
    required this.done,
    required this.loads,
    required this.mean,
    this.lines = const [],
    this.signatures,
    this.calibration,
    this.footer,
    this.footerDanger = false,
  });

  final String title;
  final DateTime? due;
  final DateTime? done;
  final List<double> loads;

  /// The register's lines: each cube's weight and density beside its load.
  final List<RegisterCube> lines;

  /// The KIPL and UEED signature columns for this day's line.
  final Widget? signatures;

  /// Why the CTM's reading that day is not verified; null when it is.
  final String? calibration;
  final double? mean;
  final String? footer;
  final bool footerDanger;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final status = context.status;
    final tested = loads.isNotEmpty;
    return Container(
      padding: const EdgeInsets.all(Space.md),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: Radii.cardAll,
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(title, style: theme.textTheme.titleSmall)),
              Text(
                tested
                    ? 'Crushed ${DateFormatters.shortDate.format(done ?? due!)}'
                    : due == null
                        ? ''
                        : 'Due ${DateFormatters.shortDate.format(due!)}',
                style: theme.textTheme.labelMedium,
              ),
            ],
          ),
          if (tested) ...[
            const SizedBox(height: Space.sm),
            Wrap(
              spacing: Space.md,
              runSpacing: Space.xs,
              children: [
                for (var i = 0; i < loads.length; i++)
                  Text(
                    'Cube ${i + 1}: ${loads[i].toStringAsFixed(0)} kN = ${_mpa(strengthMpa(loads[i]))}',
                    style: theme.textTheme.bodySmall,
                  ),
              ],
            ),
            if (lines.any((l) => l.weightG != null)) ...[
              const SizedBox(height: Space.xs),
              Wrap(
                spacing: Space.md,
                runSpacing: Space.xs,
                children: [
                  for (final l in lines)
                    if (l.weightG != null)
                      Text(
                        'Cube ${l.n}: ${l.weightG!.toStringAsFixed(0)} g, ${l.densityGcc?.toStringAsFixed(3)} g/cm³',
                        style: theme.textTheme.bodySmall,
                      ),
                ],
              ),
            ],
            if (mean != null) ...[
              const SizedBox(height: Space.xs),
              Text('Mean ${_mpa(mean!)}', style: theme.textTheme.labelLarge),
            ],
            if (calibration != null) ...[
              const SizedBox(height: Space.xs),
              Text('$calibration on the day it was crushed.',
                  style: theme.textTheme.bodySmall?.copyWith(color: status.warning, fontWeight: FontWeight.w600)),
            ],
            if (signatures != null) ...[
              const SizedBox(height: Space.sm),
              signatures!,
            ],
            if (hasOutlier(loads.map(strengthMpa).toList())) ...[
              const SizedBox(height: Space.xs),
              Text('One cube is more than 15% off the mean.',
                  style: theme.textTheme.bodySmall?.copyWith(color: status.warning)),
            ],
          ],
          if (footer != null) ...[
            const SizedBox(height: Space.xs),
            Text(footer!,
                style: theme.textTheme.bodySmall?.copyWith(color: footerDanger ? status.danger : status.success)),
          ],
        ],
      ),
    );
  }
}

/// The register's signature columns for one day's line: KIPL's and UEED's.
/// Tapping one records that it has been signed in the book (or not).
class _Signatures extends ConsumerWidget {
  const _Signatures({required this.cube, required this.age, required this.canSign});

  final CubeTest cube;
  final String age;
  final bool canSign;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final kipl = age == '7d' ? cube.signedKipl7d : cube.signedKipl28d;
    final ueed = age == '7d' ? cube.signedUeed7d : cube.signedUeed28d;
    final busy = ref.watch(qaProvider).isSubmitting;
    Future<void> toggle(String field, bool value) async {
      await ref.read(qaProvider.notifier).updateCubeRegister(cube.id, {field: value});
    }

    Widget chip(String who, bool signed, String field) => FilterChip(
          key: ValueKey('sign-$age-$who'),
          label: Text(signed ? '$who signed' : '$who not signed'),
          selected: signed,
          onSelected: canSign && !busy ? (v) => toggle(field, v) : null,
        );

    return Wrap(
      spacing: Space.sm,
      runSpacing: Space.xs,
      children: [
        chip('KIPL', kipl, age == '7d' ? 'signedKipl7d' : 'signedKipl28d'),
        chip('UEED', ueed, age == '7d' ? 'signedUeed7d' : 'signedUeed28d'),
      ],
    );
  }
}

// ───────────────────────────────────────────────────────────── cast a set

Future<void> showCastCubesSheet(BuildContext context) => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const CastCubesSheet(),
    );

/// A set of cubes cast from a pour. The break dates follow from the cast date
/// and the target strength from the grade, both on the server.
class CastCubesSheet extends ConsumerStatefulWidget {
  const CastCubesSheet({super.key});

  @override
  ConsumerState<CastCubesSheet> createState() => _CastCubesSheetState();
}

class _CastCubesSheetState extends ConsumerState<CastCubesSheet> {
  final _formKey = GlobalKey<FormState>();
  final _registerNo = TextEditingController();
  final _sample = TextEditingController();
  final _location = TextEditingController();
  final _element = TextEditingController();
  final _slump = TextEditingController();
  final _wc = TextEditingController();
  final _brand = TextEditingController();
  final _batch = TextEditingController();
  final _count = TextEditingController(text: '6');
  String _grade = 'M25';
  String _cement = 'OPC_53';
  String _curing = cubeCuringMethods.first;
  DateTime _cast = _today();
  String? _error;
  bool _tried = false;

  @override
  void dispose() {
    for (final c in [_registerNo, _sample, _location, _element, _slump, _wc, _brand, _batch, _count]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _tried = true);
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _error = null);
    final user = ref.read(currentUserProvider);
    final why = await ref.read(qaProvider.notifier).castCubes(cubeCreatePayload(
          projectId: user?.projectId ?? '',
          sampleCode: _sample.text,
          pourLocation: _location.text,
          structureElement: _element.text,
          grade: _grade,
          cementType: _cement,
          castDate: DateFormatters.toApiDate(_cast),
          curingMethod: _curing,
          batchOrMixId: _batch.text,
          cementBrand: _brand.text,
          waterCementRatio: _wc.text,
          slumpMm: _slump.text,
          cubeCount: int.tryParse(_count.text.trim()) ?? 6,
          technicianName: user?.name,
          registerNo: _registerNo.text,
        ));
    if (!mounted) return;
    if (why == null) {
      Navigator.pop(context);
    } else {
      setState(() => _error = why);
    }
  }

  String? _optionalNumber(String? v, {required double min, required double max, required String what}) {
    final t = v?.trim() ?? '';
    if (t.isEmpty) return null;
    final n = double.tryParse(t);
    if (n == null || n < min || n > max) return what;
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final status = context.status;
    final busy = ref.watch(qaProvider).isSubmitting;
    final d7 = _cast.add(const Duration(days: 7));
    final d28 = _cast.add(const Duration(days: 28));

    return Form(
      key: _formKey,
      autovalidateMode: _tried ? AutovalidateMode.onUserInteraction : AutovalidateMode.disabled,
      child: ListView(
        shrinkWrap: true,
        padding: EdgeInsets.fromLTRB(Space.xl, Space.sm, Space.xl, Space.xl + MediaQuery.viewInsetsOf(context).bottom),
        children: [
          Text('Cubes cast from a pour', style: theme.textTheme.titleMedium),
          const SizedBox(height: Space.lg),
          KiplTextField(
            key: const ValueKey('registerNo'),
            controller: _registerNo,
            label: 'Register S.No (optional)',
            hint: 'as in the book, e.g. 28',
            keyboardType: TextInputType.number,
            validator: (v) {
              final t = v?.trim() ?? '';
              if (t.isEmpty) return null;
              final n = int.tryParse(t);
              return n == null || n < 1 ? 'A whole number, as in the book' : null;
            },
          ),
          const SizedBox(height: Space.md),
          KiplTextField(
            key: const ValueKey('sampleCode'),
            controller: _sample,
            label: 'Sample number',
            hint: 'e.g. C-014',
            textCapitalization: TextCapitalization.characters,
            // With an S.No and no number, the set is REG-028.
            validator: (v) => (v?.trim().isEmpty ?? true) && int.tryParse(_registerNo.text.trim()) == null
                ? 'The number on the cube moulds, or the register S.No'
                : null,
          ),
          const SizedBox(height: Space.md),
          KiplTextField(
            key: const ValueKey('pourLocation'),
            controller: _location,
            label: 'Pour location',
            hint: 'e.g. Aeration Tank 1, raft bay 3',
            textCapitalization: TextCapitalization.sentences,
            validator: (v) => (v?.trim().isEmpty ?? true) ? 'Where the concrete went' : null,
          ),
          const SizedBox(height: Space.md),
          KiplTextField(
            controller: _element,
            label: 'Structural element (optional)',
            hint: 'e.g. Raft slab',
            textCapitalization: TextCapitalization.sentences,
          ),
          const SizedBox(height: Space.lg),
          Text('Grade', style: theme.textTheme.titleSmall),
          const SizedBox(height: Space.sm),
          Wrap(
            spacing: Space.sm,
            runSpacing: Space.sm,
            children: [
              for (final g in cubeGrades)
                ChoiceChip(label: Text(g), selected: _grade == g, onSelected: (_) => setState(() => _grade = g)),
            ],
          ),
          const SizedBox(height: Space.lg),
          Text('Cement', style: theme.textTheme.titleSmall),
          const SizedBox(height: Space.sm),
          Wrap(
            spacing: Space.sm,
            runSpacing: Space.sm,
            children: [
              for (final e in cubeCementTypes.entries)
                ChoiceChip(label: Text(e.value), selected: _cement == e.key, onSelected: (_) => setState(() => _cement = e.key)),
            ],
          ),
          const SizedBox(height: Space.lg),
          OutlinedButton.icon(
            onPressed: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: _cast,
                firstDate: DateTime(2020),
                lastDate: _today(),
              );
              if (picked != null) setState(() => _cast = picked);
            },
            icon: const Icon(Icons.event),
            label: Text('Cast on ${DateFormatters.shortDate.format(_cast)}'),
          ),
          const SizedBox(height: Space.xs),
          Text(
            keepLastWords('7-day break on ${DateFormatters.shortDate.format(d7)}, '
                '28-day on ${DateFormatters.shortDate.format(d28)}.'),
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: Space.lg),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: KiplTextField(
                  controller: _slump,
                  label: 'Slump (mm)',
                  hint: 'e.g. 100',
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  validator: (v) => _optionalNumber(v, min: 0, max: 300, what: '0 to 300 mm'),
                ),
              ),
              const SizedBox(width: Space.md),
              Expanded(
                child: KiplTextField(
                  controller: _wc,
                  label: 'w/c ratio',
                  hint: 'e.g. 0.45',
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  validator: (v) => _optionalNumber(v, min: 0.2, max: 0.8, what: '0.20 to 0.80'),
                ),
              ),
            ],
          ),
          const SizedBox(height: Space.md),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: KiplTextField(
                  controller: _brand,
                  label: 'Cement brand',
                  hint: 'e.g. UltraTech',
                  textCapitalization: TextCapitalization.words,
                ),
              ),
              const SizedBox(width: Space.md),
              Expanded(
                child: KiplTextField(
                  controller: _count,
                  label: 'Cubes cast',
                  keyboardType: TextInputType.number,
                  validator: (v) {
                    final n = int.tryParse(v?.trim() ?? '');
                    return n == null || n < 1 || n > 24 ? '1 to 24' : null;
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: Space.md),
          KiplTextField(
            controller: _batch,
            label: 'Batch or mix design (optional)',
            hint: 'e.g. RMC ticket 4471',
          ),
          const SizedBox(height: Space.md),
          DropdownButtonFormField<String>(
            initialValue: _curing,
            decoration: const InputDecoration(labelText: 'Curing'),
            items: [for (final m in cubeCuringMethods) DropdownMenuItem(value: m, child: Text(m))],
            onChanged: (v) => setState(() => _curing = v ?? _curing),
          ),
          const SizedBox(height: Space.xl),
          SizedBox(
            height: Sizes.control,
            child: FilledButton.icon(
              key: const ValueKey('saveCast'),
              onPressed: busy ? null : _save,
              icon: const Icon(Icons.save_outlined),
              label: const Text('Record cubes'),
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: Space.md),
            Text(_error!, style: theme.textTheme.bodySmall?.copyWith(color: status.danger)),
          ],
        ],
      ),
    );
  }
}
