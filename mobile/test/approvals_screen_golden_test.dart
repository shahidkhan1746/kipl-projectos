import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kipl_projectos/features/approvals/approvals_provider.dart';
import 'package:kipl_projectos/features/approvals/screens/approvals_screen.dart';
import 'package:kipl_projectos/shared/theme/app_theme.dart';

import 'support/platform_mocks.dart';

/// The manager's approval queue, with the instrument panel at its head.
void main() {
  setUp(installPlatformMocks);

  Future<void> shoot(WidgetTester tester, ApprovalsState state, String name, {double textScale = 1.0}) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [approvalsProvider.overrideWith((ref) => _SeededApprovals(Dio(), 'p1', state))],
        child: MaterialApp(
          theme: AppTheme.dark,
          debugShowCheckedModeBanner: false,
          home: Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
              child: const ApprovalsScreen(),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/approvals_$name.png'));
  }

  const queue = ApprovalsState(
    pendingDiaries: [
      PendingDiaryItem(
        id: 'd1',
        date: '2026-12-07',
        weatherCondition: 'cloudy',
        hoursLostWeather: 1.5,
        totalManpower: 39,
        workExecuted: 'RCC pour, Aeration Tank Zone 2; excavation for pipe laying at Ch. 1+250.',
        submittedBy: 'Wajih',
        status: 'submitted',
      ),
      PendingDiaryItem(id: 'd2', date: '2026-12-06', totalManpower: 31, submittedBy: 'Rinku', status: 'submitted'),
    ],
    openNcrsCount: 2,
    pendingOrdersCount: 1,
  );

  testWidgets('approvals — two diaries waiting', (t) async {
    await shoot(t, queue, 'queue');
    expect(find.text('2 diaries to sign'), findsOneWidget);
    expect(find.text('Waiting on you'), findsOneWidget);
  });

  testWidgets('approvals — queue clear', (t) async {
    await shoot(t, const ApprovalsState(), 'clear');
    expect(find.text('Queue clear'), findsOneWidget);
    expect(find.text('Every submitted diary has been signed off.'), findsOneWidget);
  });

  testWidgets('approvals — at 200% system text', (t) async {
    await shoot(t, queue, 'large_text', textScale: 2.0);
  });
}

class _SeededApprovals extends ApprovalsNotifier {
  _SeededApprovals(super.dio, super.projectId, this._seed);

  final ApprovalsState _seed;

  @override
  Future<void> fetchPendingApprovals() async => state = _seed;
}
