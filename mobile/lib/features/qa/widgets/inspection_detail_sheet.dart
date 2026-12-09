import 'package:flutter/material.dart';

import '../../../core/utils/date_formatters.dart';
import '../../../shared/theme/status_colors.dart';
import '../../../shared/theme/tokens.dart';
import '../../../shared/widgets/instrument.dart';
import '../../../shared/widgets/status_pill.dart';
import '../qa_provider.dart';
import 'qa_photos.dart';

Future<void> showInspectionDetail(BuildContext context, QaInspectionItem inspection) => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => InspectionDetailSheet(inspection: inspection),
    );

/// One inspection, every question and its answer.
///
/// The list showed "6 passed, 2 failed" and nothing more, so the two failures
/// that decide whether an NCR is raised could only be read on the website.
/// Failures come first here, since they are why anyone opens it.
class InspectionDetailSheet extends StatelessWidget {
  const InspectionDetailSheet({super.key, required this.inspection});

  final QaInspectionItem inspection;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final status = context.status;
    final i = inspection;
    final failed = i.responses.where((r) => r.result == 'fail').toList();
    final rest = i.responses.where((r) => r.result != 'fail').toList();
    final date = DateFormatters.parseApiDate(i.date);
    final resultType = switch (i.overallResult) {
      'passed' => StatusPillType.success,
      'conditional' => StatusPillType.warning,
      'failed' => StatusPillType.error,
      _ => StatusPillType.neutral,
    };
    final where = [
      if (i.location?.isNotEmpty == true) i.location!,
      if (i.chainage?.isNotEmpty == true) 'Ch. ${i.chainage}',
    ].join(' · ');

    return ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.fromLTRB(Space.xl, Space.sm, Space.xl, Space.xl),
      children: [
        Text(i.workItem, style: theme.textTheme.titleMedium),
        const SizedBox(height: Space.sm),
        Wrap(
          spacing: Space.sm,
          runSpacing: Space.xs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            StatusPill(label: i.isDraft ? 'DRAFT' : i.overallResult.toUpperCase(), type: resultType),
            if (i.ncrRaised) const StatusPill(label: 'NCR raised', type: StatusPillType.warning, emphasis: StatusEmphasis.subtle),
          ],
        ),
        const SizedBox(height: Space.md),
        Text(
          [
            if (date != null) DateFormatters.formatIndian(date),
            if (i.inspectedBy.isNotEmpty) 'by ${i.inspectedBy}',
          ].join(' '),
          style: theme.textTheme.bodySmall,
        ),
        if (where.isNotEmpty) Text(where, style: theme.textTheme.bodySmall),
        if (i.contractorRep != null || i.engineerRep != null)
          Text(
            [
              if (i.contractorRep != null) 'Contractor: ${i.contractorRep}',
              if (i.engineerRep != null) 'Engineer: ${i.engineerRep}',
            ].join(' · '),
            style: theme.textTheme.bodySmall,
          ),
        if (i.isDraft) ...[
          const SizedBox(height: Space.md),
          NoteCard(
            icon: Icons.edit_note,
            tone: theme.colorScheme.outline,
            text: 'A draft started on the website. It has no result until it is submitted there.',
          ),
        ],
        const SizedBox(height: Space.lg),
        Text(
          '${i.passCount} passed · ${i.failCount} failed · ${i.naCount} not applicable',
          style: theme.textTheme.labelLarge,
        ),
        const SizedBox(height: Space.md),
        if (i.responses.isEmpty)
          Text('No answers were recorded on this inspection.', style: theme.textTheme.bodySmall)
        else ...[
          for (final r in failed) _ResponseRow(response: r),
          if (failed.isNotEmpty && rest.isNotEmpty) const SizedBox(height: Space.sm),
          for (final r in rest) _ResponseRow(response: r),
        ],
        if (i.remarks?.isNotEmpty == true) ...[
          const SizedBox(height: Space.lg),
          const SectionLabel('Notes'),
          const SizedBox(height: Space.xs),
          Text(i.remarks!, style: theme.textTheme.bodyMedium),
        ],
        if (i.photos.isNotEmpty) ...[
          const SizedBox(height: Space.lg),
          const SectionLabel('Photos'),
          const SizedBox(height: Space.sm),
          QaPhotoStrip(urls: i.photos, label: 'Inspection photo'),
        ],
        if (failed.isNotEmpty && !i.ncrRaised) ...[
          const SizedBox(height: Space.lg),
          NoteCard(
            icon: Icons.report_outlined,
            tone: status.warning,
            text: failed.length == 1
                ? 'One check failed and no NCR was raised from this inspection.'
                : '${failed.length} checks failed and no NCR was raised from this inspection.',
          ),
        ],
      ],
    );
  }
}

class _ResponseRow extends StatelessWidget {
  const _ResponseRow({required this.response});

  final QaResponse response;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (label, type, tone) = switch (response.result) {
      'pass' => ('Pass', StatusPillType.success, EdgeTone.green),
      'fail' => ('Fail', StatusPillType.error, EdgeTone.red),
      _ => ('N/A', StatusPillType.neutral, EdgeTone.slate),
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: Space.sm),
      child: EdgeCard(
        tone: tone,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: Text(response.question, style: theme.textTheme.bodyMedium)),
                const SizedBox(width: Space.sm),
                StatusPill(label: label, type: type),
              ],
            ),
            if (response.remarks != null) ...[
              const SizedBox(height: Space.xs),
              Text(response.remarks!, style: theme.textTheme.bodySmall),
            ],
            if (response.photos.isNotEmpty) ...[
              const SizedBox(height: Space.sm),
              QaPhotoStrip(urls: response.photos, size: 64, label: 'Photo for this check'),
            ],
          ],
        ),
      ),
    );
  }
}
