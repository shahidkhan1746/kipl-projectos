import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/utils/date_formatters.dart';
import '../../../shared/theme/status_colors.dart';
import '../../../shared/theme/tokens.dart';
import '../../../shared/widgets/kipl_text_field.dart';
import '../diesel_provider.dart';

/// How a payment to the pump was made: the server's list, in its order.
const paymentModes = ['NEFT', 'RTGS', 'IMPS', 'UPI', 'Cheque', 'Cash'];

/// Opens the payment form for managers and accounts. Returns true once saved.
Future<bool?> showPumpPaymentSheet(BuildContext context, PumpSummary pump) => showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => PumpPaymentSheet(pump: pump),
    );

/// A payment to the filling station, with the bank's receipt.
///
/// The receipt is a photo: of the bank's confirmation screen, a screenshot
/// from the gallery, or the cheque. A PDF can be attached on the website.
/// Saved online only, since money is not something to queue on a phone.
class PumpPaymentSheet extends ConsumerStatefulWidget {
  const PumpPaymentSheet({super.key, required this.pump, this.picker});

  final PumpSummary pump;

  /// For tests; the real picker otherwise.
  final ImagePicker? picker;

  @override
  ConsumerState<PumpPaymentSheet> createState() => _PumpPaymentSheetState();
}

class _PumpPaymentSheetState extends ConsumerState<PumpPaymentSheet> {
  final _formKey = GlobalKey<FormState>();
  final _amount = TextEditingController();
  final _reference = TextEditingController();
  final _remarks = TextEditingController();
  DateTime _date = DateTime.now();
  String? _mode = 'NEFT';
  XFile? _receipt;
  bool _saving = false;
  String? _error;

  /// One per form: pressing Save again after a lost reply sends the same key,
  /// and the server answers with the payment already saved.
  final _requestKey = 'pay-${DateTime.now().microsecondsSinceEpoch}-${Random.secure().nextInt(1 << 32).toRadixString(16)}';

  @override
  void dispose() {
    for (final c in [_amount, _reference, _remarks]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      // The server takes any past date; old payments are entered late too.
      firstDate: DateTime(2020),
      lastDate: now,
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _pickReceipt(ImageSource source) async {
    try {
      final file = await (widget.picker ?? ImagePicker()).pickImage(source: source, imageQuality: 85, maxWidth: 2400);
      if (file != null) setState(() => _receipt = file);
    } catch (_) {
      setState(() => _error = source == ImageSource.camera ? 'The camera could not be opened.' : 'The gallery could not be opened.');
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    final notifier = ref.read(dieselProvider.notifier);
    final ok = await notifier.recordPayment(
      date: DateFormatters.toApiDate(_date),
      amount: double.parse(_amount.text.trim()),
      mode: _mode,
      reference: _reference.text,
      remarks: _remarks.text,
      receiptPath: _receipt?.path,
      supplierId: widget.pump.supplierId,
      requestKey: _requestKey,
    );
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop(true);
    } else {
      setState(() {
        _saving = false;
        _error = ref.read(dieselProvider).error ?? 'Could not save the payment.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final status = context.status;
    final amount = double.tryParse(_amount.text.trim());
    final after = amount != null && amount > 0 ? widget.pump.balance + amount : null;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Form(
        key: _formKey,
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(Space.gutter, Space.lg, Space.gutter, Space.xxl),
          children: [
            Text('Payment to ${widget.pump.supplierName}', style: theme.textTheme.titleMedium),
            const SizedBox(height: Space.xs),
            Text('Advance now ${rupeesLabel(widget.pump.balance)}', style: theme.textTheme.bodySmall),
            const SizedBox(height: Space.lg),
            OutlinedButton.icon(
              key: const ValueKey('payDate'),
              onPressed: _saving ? null : _pickDate,
              icon: const Icon(Icons.event_outlined, size: Sizes.icon),
              label: Text('Paid on ${DateFormatters.shortDate.format(_date)}'),
            ),
            const SizedBox(height: Space.md),
            KiplTextField(
              key: const ValueKey('payAmount'),
              controller: _amount,
              label: 'Amount (₹)',
              hint: 'e.g. 1000000',
              prefixIcon: Icons.currency_rupee,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              enabled: !_saving,
              onChanged: (_) => setState(() {}),
              validator: (v) {
                final n = double.tryParse((v ?? '').trim());
                if (n == null || n < 1) return 'Enter the amount paid';
                if (((n * 100) - (n * 100).round()).abs() > 1e-6) return 'Two decimal places at most';
                return null;
              },
            ),
            const SizedBox(height: Space.md),
            Text('Paid by', style: theme.textTheme.labelMedium),
            const SizedBox(height: Space.xs),
            Wrap(
              spacing: Space.sm,
              runSpacing: Space.sm,
              children: [
                for (final m in paymentModes)
                  ChoiceChip(
                    label: Text(m),
                    selected: _mode == m,
                    onSelected: _saving ? null : (on) => setState(() => _mode = on ? m : null),
                  ),
              ],
            ),
            const SizedBox(height: Space.md),
            KiplTextField(
              key: const ValueKey('payReference'),
              controller: _reference,
              label: _mode == 'Cheque' ? 'Cheque number' : 'Bank reference',
              hint: _mode == 'Cheque' ? null : 'e.g. 815394703',
              prefixIcon: Icons.tag,
              enabled: !_saving,
              validator: (v) => (v ?? '').trim().length > 80 ? '80 characters at most' : null,
            ),
            const SizedBox(height: Space.md),
            KiplTextField(
              key: const ValueKey('payRemarks'),
              controller: _remarks,
              label: 'Remarks',
              hint: 'e.g. Advance for December',
              enabled: !_saving,
              maxLines: 2,
              textCapitalization: TextCapitalization.sentences,
            ),
            const SizedBox(height: Space.lg),
            Text('Bank receipt or cheque (photo)', style: theme.textTheme.labelMedium),
            const SizedBox(height: Space.xs),
            if (_receipt != null)
              Container(
                padding: const EdgeInsets.all(Space.md),
                decoration: BoxDecoration(
                  color: status.success.withValues(alpha: 0.10),
                  borderRadius: Radii.controlAll,
                  border: Border.all(color: status.success.withValues(alpha: 0.35)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.receipt_long_outlined, size: Sizes.icon, color: status.success),
                    const SizedBox(width: Space.sm),
                    Expanded(child: Text(_receipt!.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: theme.textTheme.bodySmall)),
                    IconButton(
                      tooltip: 'Remove the receipt',
                      icon: const Icon(Icons.close),
                      onPressed: _saving ? null : () => setState(() => _receipt = null),
                    ),
                  ],
                ),
              )
            else
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _saving ? null : () => _pickReceipt(ImageSource.camera),
                      icon: const Icon(Icons.photo_camera_outlined, size: Sizes.icon),
                      label: const Text('Camera'),
                    ),
                  ),
                  const SizedBox(width: Space.md),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _saving ? null : () => _pickReceipt(ImageSource.gallery),
                      icon: const Icon(Icons.photo_library_outlined, size: Sizes.icon),
                      label: const Text('Gallery'),
                    ),
                  ),
                ],
              ),
            const SizedBox(height: Space.xs),
            Text('Optional. Kept with the payment for accounts and audit; a PDF can be attached on the website.',
                style: theme.textTheme.bodySmall),
            if (after != null) ...[
              const SizedBox(height: Space.lg),
              Text('The advance goes from ${rupeesLabel(widget.pump.balance)} to ${rupeesLabel(after)}.',
                  style: theme.textTheme.bodyMedium),
            ],
            if (_error != null) ...[
              const SizedBox(height: Space.md),
              Text(_error!, style: theme.textTheme.bodySmall?.copyWith(color: status.danger)),
            ],
            const SizedBox(height: Space.xl),
            SizedBox(
              height: Sizes.control,
              child: FilledButton.icon(
                onPressed: _saving ? null : _save,
                icon: _saving
                    ? const SizedBox(width: Sizes.icon, height: Sizes.icon, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Icon(Icons.check),
                label: Text(_saving ? (_receipt != null ? 'Uploading the receipt…' : 'Saving…') : 'Save payment'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
