import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../shared/theme/status_colors.dart';
import '../../../shared/theme/tokens.dart';
import '../diesel_provider.dart';

/// Opens a link outside the app, in the phone's browser. Tests replace it.
final externalUrlOpenerProvider = Provider<Future<bool> Function(Uri)>(
  (ref) => (uri) => launchUrl(uri, mode: LaunchMode.externalApplication),
);

const _monthNames = [
  'January', 'February', 'March', 'April', 'May', 'June',
  'July', 'August', 'September', 'October', 'November', 'December',
];

String _ym(int year, int month) => '$year-${month.toString().padLeft(2, '0')}';

/// The months a report can be had for, newest first, as YYYY-MM: this one
/// (so far) and the eleven before it.
List<String> reportMonths(DateTime now, {int count = 12}) => [
      for (var i = 0; i < count; i++)
        _ym(DateTime(now.year, now.month - i).year, DateTime(now.year, now.month - i).month),
    ];

/// "December 2026", or "December 2026 (so far)" for the month running.
String reportMonthLabel(String month, DateTime now) {
  final name = '${_monthNames[int.parse(month.substring(5, 7)) - 1]} ${month.substring(0, 4)}';
  return month == _ym(now.year, now.month) ? '$name (so far)' : name;
}

/// The monthly report for [fuel] ('diesel' or 'petrol'), as a PDF.
Future<void> showFuelReportSheet(
  BuildContext context, {
  required StateNotifierProvider<DieselNotifier, DieselState> provider,
  required String fuel,
}) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => FuelReportSheet(provider: provider, fuel: fuel),
    );

/// Pick a month and download its report.
///
/// The PDF is the website's monthly report: stock, spend and rates, each
/// machine, what went to hire firms and staff, the pump account and the gaps
/// in the register, with the sign-off lines. The server makes it; the app asks
/// for a link that works for ten minutes and hands it to the phone's browser,
/// which saves the file to Downloads, ready to open, print or send on.
class FuelReportSheet extends ConsumerStatefulWidget {
  const FuelReportSheet({super.key, required this.provider, required this.fuel});

  final StateNotifierProvider<DieselNotifier, DieselState> provider;
  final String fuel;

  @override
  ConsumerState<FuelReportSheet> createState() => _FuelReportSheetState();
}

class _FuelReportSheetState extends ConsumerState<FuelReportSheet> {
  late final DateTime _now = clock.now();
  late final List<String> _months = reportMonths(_now);
  late String _month = _months.first;
  bool _busy = false;
  String? _error;

  String get _fuelTitle => widget.fuel == 'petrol' ? 'Petrol' : 'Diesel';

  Future<void> _download() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final link = await ref.read(widget.provider.notifier).reportLink(_month);
    if (!mounted) return;
    if (link.url == null) {
      setState(() {
        _busy = false;
        _error = link.error;
      });
      return;
    }
    final uri = Uri.tryParse(link.url!);
    final opened = uri != null && await ref.read(externalUrlOpenerProvider)(uri).catchError((_) => false);
    if (!mounted) return;
    if (opened) {
      final messenger = ScaffoldMessenger.maybeOf(context);
      Navigator.of(context).pop();
      messenger?.showSnackBar(SnackBar(
        content: Text('Downloading the ${reportMonthLabel(_month, _now)} report. It will be in your Downloads.'),
      ));
    } else {
      setState(() {
        _busy = false;
        _error = 'No browser opened the report. Install or enable a browser, then try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final status = context.status;
    return ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.fromLTRB(Space.gutter, Space.lg, Space.gutter, Space.xxl),
      children: [
        Text('$_fuelTitle monthly report', style: theme.textTheme.titleMedium),
        const SizedBox(height: Space.xs),
        Text(
          'A PDF of the month: stock, purchases and rates, each machine, hire firms and staff'
          '${widget.fuel == 'diesel' ? ', the pump account' : ''} and any gaps in the register, '
          'with lines to sign. It downloads through your phone\'s browser.',
          style: theme.textTheme.bodySmall,
        ),
        const SizedBox(height: Space.lg),
        DropdownButtonFormField<String>(
          key: const ValueKey('reportMonth'),
          initialValue: _month,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'Month', prefixIcon: Icon(Icons.calendar_month_outlined)),
          items: [
            for (final m in _months) DropdownMenuItem(value: m, child: Text(reportMonthLabel(m, _now))),
          ],
          onChanged: _busy ? null : (m) => setState(() => _month = m ?? _month),
        ),
        if (_month == _months.first) ...[
          const SizedBox(height: Space.xs),
          Text('The month is still running: the report covers it up to today.', style: theme.textTheme.bodySmall),
        ],
        if (_error != null) ...[
          const SizedBox(height: Space.md),
          Text(_error!, style: theme.textTheme.bodySmall?.copyWith(color: status.danger)),
        ],
        const SizedBox(height: Space.xl),
        SizedBox(
          height: Sizes.control,
          child: FilledButton.icon(
            key: const ValueKey('downloadReport'),
            onPressed: _busy ? null : _download,
            icon: _busy
                ? const SizedBox(width: Sizes.icon, height: Sizes.icon, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : const Icon(Icons.download_outlined),
            label: Text(_busy ? 'Preparing the report…' : 'Download PDF'),
          ),
        ),
      ],
    );
  }
}
