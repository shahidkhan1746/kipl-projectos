import 'package:clock/clock.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kipl_projectos/core/sync/sync_service.dart';
import 'package:kipl_projectos/features/diary/diary_provider.dart';
import 'package:kipl_projectos/features/diary/screens/diary_screen.dart';
import 'package:kipl_projectos/shared/theme/app_theme.dart';

import 'support/platform_mocks.dart';

/// The site diary, with the instrument panel at its head: who is on site and
/// the hours lost, live as the supervisor fills the form in.
void main() {
  setUp(installPlatformMocks);

  final today = DateTime(2026, 12, 8, 17, 30);

  Future<void> shoot(WidgetTester tester, DiaryState state, String name, {double textScale = 1.0, ThemeData? theme}) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await withClock(Clock.fixed(today), () async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            diaryProvider.overrideWith((ref) => _SeededDiary(Dio(), 'p1', ref.watch(syncServiceProvider.notifier), state)),
          ],
          child: MaterialApp(
            theme: theme ?? AppTheme.dark,
            debugShowCheckedModeBanner: false,
            home: Builder(
              builder: (context) => MediaQuery(
                data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
                child: const DiaryScreen(),
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 400));
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/diary_$name.png'));
    });
  }

  const draft = DiaryState(
    date: '2026-12-08',
    diaryId: 'd1',
    weather: 'cloudy',
    hoursLost: 1.5,
    skilledLabour: 14,
    unskilledLabour: 22,
    supervisoryLabour: 3,
  );

  testWidgets('diary — a draft, 39 on site, 1.5 h lost', (t) async {
    await shoot(t, draft, 'draft');
    expect(find.text('39 on site'), findsOneWidget);
    expect(find.text('Draft'), findsOneWidget);
    expect(find.text('Hours lost'), findsOneWidget);
  });

  testWidgets('diary — not started today', (t) async {
    await shoot(t, const DiaryState(date: '2026-12-08'), 'new');
    expect(find.text('Not recorded yet'), findsOneWidget);
    expect(find.text('0 on site'), findsOneWidget);
  });

  testWidgets('diary — approved and locked', (t) async {
    await shoot(t, const DiaryState(date: '2026-12-08', diaryId: 'd1', status: 'approved', skilledLabour: 10), 'approved');
    expect(find.text('Approved'), findsWidgets);
    expect(find.textContaining('can no longer be'), findsOneWidget);
  });

  testWidgets('diary — at 200% system text', (t) async {
    await shoot(t, draft, 'large_text', textScale: 2.0);
  });

  testWidgets('diary — light theme', (t) async {
    await shoot(t, draft, 'light', theme: AppTheme.light);
  });
}

/// The real notifier, its load stubbed out so the screenshot does not race a
/// network call.
class _SeededDiary extends DiaryNotifier {
  _SeededDiary(super.dio, super.projectId, super.sync, this._seed);

  final DiaryState _seed;

  @override
  Future<void> loadTodayDiary() async => state = _seed;
}
