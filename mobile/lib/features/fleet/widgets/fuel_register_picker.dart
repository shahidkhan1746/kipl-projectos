import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../shared/theme/tokens.dart';
import '../../../shared/widgets/instrument.dart';

/// Lets site staff open either the Diesel register or the Petrol register
/// from the existing More menu row or the Plant & Fleet logbook header.
Future<void> showFuelRegisterPicker(BuildContext context) {
  final router = GoRouter.of(context);
  return showModalBottomSheet<void>(
    context: context,
    useSafeArea: true,
    builder: (sheetContext) {
      final theme = Theme.of(sheetContext);
      final primary = theme.colorScheme.primary;
      return Padding(
        padding: const EdgeInsets.fromLTRB(
          Space.gutter,
          Space.sm,
          Space.gutter,
          Space.xxl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Fuel registers', style: theme.textTheme.titleMedium),
            const SizedBox(height: Space.xs),
            Text(
              'Pick which site fuel register to open.',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: Space.md),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: IconBadge(
                icon: Icons.local_gas_station_outlined,
                tone: primary,
              ),
              title: const Text('Diesel register'),
              subtitle: const Text(
                'Stock, purchases, pump advance & plant issues',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.pop(sheetContext);
                router.push('/diesel');
              },
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const IconBadge(
                icon: Icons.local_gas_station_outlined,
                tone: Color(0xFF0D9488),
              ),
              title: const Text('Petrol register'),
              subtitle: const Text(
                'Stock, purchases, concrete cutters & field bikes',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.pop(sheetContext);
                router.push('/petrol');
              },
            ),
          ],
        ),
      );
    },
  );
}
