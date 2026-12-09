import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/auth/auth_provider.dart';
import '../../../core/utils/date_formatters.dart';
import '../../../shared/theme/status_colors.dart';
import '../../../shared/theme/tokens.dart';
import '../../../shared/widgets/instrument.dart';
import '../../../shared/widgets/kipl_text_field.dart';
import '../../../shared/widgets/status_pill.dart';
import '../qa_provider.dart';
import 'qa_photos.dart';

Future<void> showNcrDetail(BuildContext context, String ncrId) => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => NcrDetailSheet(ncrId: ncrId),
    );

/// The status of an NCR in words, for its pill.
String ncrStatusLabel(NcrItem ncr) => switch (ncr.status) {
      'closed' => 'Closed',
      'rejected' => 'Rejected',
      _ when ncr.isVerified => 'Verified, awaiting correction',
      _ => 'Open',
    };

/// One NCR, from the defect to its correction.
///
/// A major or critical NCR goes raised, verified, closed, and the person who
/// verifies it cannot close it. The app had no verify step, so a major NCR
/// raised on site could not be closed from site at all: the close came back
/// refused with a message about a step the app did not offer.
class NcrDetailSheet extends ConsumerStatefulWidget {
  const NcrDetailSheet({super.key, required this.ncrId});

  final String ncrId;

  @override
  ConsumerState<NcrDetailSheet> createState() => _NcrDetailSheetState();
}

class _NcrDetailSheetState extends ConsumerState<NcrDetailSheet> {
  final _formKey = GlobalKey<FormState>();
  final _action = TextEditingController();
  final _rootCause = TextEditingController();
  final List<QaPhoto> _photos = [];
  bool _photoBusy = false;
  String? _error;
  bool _tried = false;

  @override
  void dispose() {
    _action.dispose();
    _rootCause.dispose();
    super.dispose();
  }

  Future<void> _addPhoto(ImageSource source) async {
    setState(() {
      _photoBusy = true;
      _error = null;
    });
    try {
      final room = 4 - _photos.where((p) => p.pending != null).length;
      final photo = await ref.read(qaProvider.notifier).takePhoto(source, offlineRoom: room);
      if (photo != null && mounted) setState(() => _photos.add(photo));
    } catch (e) {
      if (mounted) setState(() => _error = e is String ? e : 'The photo could not be added.');
    } finally {
      if (mounted) setState(() => _photoBusy = false);
    }
  }

  Future<void> _verify() async {
    setState(() => _error = null);
    final why = await ref.read(qaProvider.notifier).verifyNcr(widget.ncrId);
    if (mounted && why != null) setState(() => _error = why);
  }

  Future<void> _close(NcrItem ncr) async {
    setState(() => _tried = true);
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _error = null);
    final ok = await ref.read(qaProvider.notifier).closeNcr(
          ncr.id,
          _action.text,
          rootCause: _rootCause.text,
          photos: _photos,
        );
    if (!mounted) return;
    if (ok) {
      Navigator.pop(context);
    } else {
      setState(() => _error = ref.read(qaProvider).error ?? 'The NCR could not be closed.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final status = context.status;
    final state = ref.watch(qaProvider);
    final user = ref.watch(currentUserProvider);
    final canManage = user?.canManageQuality == true;
    final ncr = state.ncrs.where((n) => n.id == widget.ncrId).firstOrNull;
    if (ncr == null) {
      return const SizedBox(height: 200, child: Center(child: Text('This NCR is no longer in the list.')));
    }

    final target = DateFormatters.parseApiDate(ncr.targetDate);
    final today = clock.now();
    final overdue = ncr.isOpen && target != null && target.isBefore(DateTime(today.year, today.month, today.day));
    final iVerified = ncr.isVerified && ncr.verifiedBy == user?.id;
    final severityType = switch (ncr.severity) {
      'critical' => StatusPillType.error,
      'major' => StatusPillType.warning,
      _ => StatusPillType.neutral,
    };

    return Form(
      key: _formKey,
      autovalidateMode: _tried ? AutovalidateMode.onUserInteraction : AutovalidateMode.disabled,
      child: ListView(
        shrinkWrap: true,
        padding: EdgeInsets.fromLTRB(
          Space.xl,
          Space.sm,
          Space.xl,
          Space.xl + MediaQuery.viewInsetsOf(context).bottom,
        ),
        children: [
          Text(ncr.ncrNo, style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.outline)),
          const SizedBox(height: Space.xs),
          Text(ncr.title, style: theme.textTheme.titleMedium),
          const SizedBox(height: Space.sm),
          Wrap(
            spacing: Space.sm,
            runSpacing: Space.xs,
            children: [
              StatusPill(
                label: ncrStatusLabel(ncr),
                type: !ncr.isOpen
                    ? StatusPillType.success
                    : ncr.isVerified
                        ? StatusPillType.info
                        : StatusPillType.error,
              ),
              StatusPill(label: ncr.severity.toUpperCase(), type: severityType),
            ],
          ),
          const SizedBox(height: Space.lg),
          _Trail(ncr: ncr),
          const SizedBox(height: Space.lg),
          Text(ncr.description, style: theme.textTheme.bodyMedium),
          if (ncr.location != null) ...[
            const SizedBox(height: Space.sm),
            _Fact(icon: Icons.place_outlined, text: ncr.location!),
          ],
          if (target != null && ncr.isOpen) ...[
            const SizedBox(height: Space.xs),
            _Fact(
              icon: Icons.event_outlined,
              text: overdue
                  ? 'Target ${DateFormatters.formatIndian(target)}, overdue'
                  : 'Target ${DateFormatters.formatIndian(target)}',
              color: overdue ? status.danger : null,
            ),
          ],
          if (ncr.rootCause != null) ...[
            const SizedBox(height: Space.xs),
            _Fact(icon: Icons.search, text: 'Root cause: ${ncr.rootCause}'),
          ],
          if (ncr.photos.isNotEmpty) ...[
            const SizedBox(height: Space.lg),
            const SectionLabel('The defect'),
            const SizedBox(height: Space.sm),
            QaPhotoStrip(urls: ncr.photos, label: 'Defect photo'),
          ],
          if (!ncr.isOpen && ncr.correctiveAction != null) ...[
            const SizedBox(height: Space.lg),
            const SectionLabel('The correction'),
            const SizedBox(height: Space.sm),
            Text(ncr.correctiveAction!, style: theme.textTheme.bodyMedium),
            if (ncr.closurePhotos.isNotEmpty) ...[
              const SizedBox(height: Space.sm),
              QaPhotoStrip(urls: ncr.closurePhotos, label: 'Correction photo'),
            ],
          ],
          if (canManage && ncr.isOpen) ...[
            const SizedBox(height: Space.xl),
            if (ncr.needsVerification) ...[
              NoteCard(
                icon: Icons.fact_check_outlined,
                tone: theme.colorScheme.primary,
                text: 'A ${ncr.severity} NCR is verified before it is closed. Verify it '
                    'once you have seen the defect is as described. Whoever verifies it '
                    'cannot also close it.',
              ),
              const SizedBox(height: Space.md),
              SizedBox(
                height: Sizes.control,
                child: FilledButton.icon(
                  key: const ValueKey('verifyNcr'),
                  onPressed: state.isSubmitting ? null : _verify,
                  icon: const Icon(Icons.verified_outlined),
                  label: const Text('Verify NCR'),
                ),
              ),
            ] else if (iVerified)
              NoteCard(
                icon: Icons.people_outline,
                tone: theme.colorScheme.primary,
                text: 'You verified this NCR, so someone else records the correction and closes it.',
              )
            else ...[
              const SectionLabel('Record the correction'),
            const SizedBox(height: Space.sm),
              KiplTextField(
                key: const ValueKey('correctiveAction'),
                controller: _action,
                label: 'Corrective action completed',
                hint: 'e.g. Honeycombed area chipped out and re-poured with M25',
                maxLines: 3,
                textCapitalization: TextCapitalization.sentences,
                // A closed NCR with no correction recorded says the defect
                // went away and not how.
                validator: (v) => (v?.trim().isEmpty ?? true) ? 'Record what was done to correct it' : null,
              ),
              if (ncr.rootCause == null) ...[
                const SizedBox(height: Space.md),
                KiplTextField(
                  controller: _rootCause,
                  label: 'Root cause (optional)',
                  hint: 'e.g. Needle vibrator not reaching the wall base',
                  maxLines: 2,
                  textCapitalization: TextCapitalization.sentences,
                ),
              ],
              const SizedBox(height: Space.md),
              Text('Photos of the correction', style: theme.textTheme.titleSmall),
              const SizedBox(height: Space.sm),
              QaPhotoPicker(
                photos: _photos,
                busy: _photoBusy,
                max: 6,
                onAdd: _addPhoto,
                onRemove: (i) => setState(() => _photos.removeAt(i)),
              ),
              const SizedBox(height: Space.lg),
              SizedBox(
                height: Sizes.control,
                child: FilledButton.icon(
                  key: const ValueKey('closeNcr'),
                  onPressed: state.isSubmitting || _photoBusy ? null : () => _close(ncr),
                  icon: const Icon(Icons.task_alt),
                  label: const Text('Close NCR'),
                ),
              ),
            ],
          ],
          if (_error != null) ...[
            const SizedBox(height: Space.md),
            Text(_error!, style: theme.textTheme.bodySmall?.copyWith(color: status.danger)),
          ],
        ],
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.icon, required this.text, this.color});

  final IconData icon;
  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: Sizes.iconInline, color: color ?? theme.colorScheme.outline),
        const SizedBox(width: Space.sm),
        Expanded(child: Text(text, style: theme.textTheme.bodySmall?.copyWith(color: color))),
      ],
    );
  }
}

/// Raised, verified, closed: where this NCR has got to, as three steps.
class _Trail extends StatelessWidget {
  const _Trail({required this.ncr});

  final NcrItem ncr;

  @override
  Widget build(BuildContext context) {
    final raised = DateFormatters.parseApiDate(ncr.date);
    final closed = DateFormatters.parseApiDate(ncr.closedDate);
    final verifyNeeded = ncr.severity == 'major' || ncr.severity == 'critical';
    return Column(
      children: [
        _Step(
          done: true,
          title: 'Raised',
          detail: [
            if (raised != null) DateFormatters.formatIndian(raised),
            if (ncr.raisedBy != null) 'by ${ncr.raisedBy}',
          ].join(' '),
        ),
        _Step(
          done: ncr.isVerified,
          skipped: !ncr.isVerified && !verifyNeeded,
          title: 'Verified',
          detail: ncr.isVerified
              ? DateFormatters.formatIndian(ncr.verifiedAt?.toLocal())
              : verifyNeeded
                  ? 'Needed before a ${ncr.severity} NCR closes'
                  : 'Not needed for a minor NCR',
        ),
        _Step(
          done: ncr.status == 'closed',
          last: true,
          title: 'Closed',
          detail: closed != null ? DateFormatters.formatIndian(closed) : 'Once the correction is recorded',
        ),
      ],
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.done, required this.title, required this.detail, this.skipped = false, this.last = false});

  final bool done;
  final bool skipped;
  final bool last;
  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final status = context.status;
    final color = done ? status.success : theme.colorScheme.outlineVariant;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Column(
            children: [
              Icon(
                done
                    ? Icons.check_circle
                    : skipped
                        ? Icons.remove_circle_outline
                        : Icons.radio_button_unchecked,
                size: 20,
                color: done ? status.success : theme.colorScheme.outline,
              ),
              if (!last) Expanded(child: Container(width: 2, color: color)),
            ],
          ),
          const SizedBox(width: Space.md),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: last ? 0 : Space.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: theme.textTheme.titleSmall),
                  Text(detail, style: theme.textTheme.bodySmall),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
