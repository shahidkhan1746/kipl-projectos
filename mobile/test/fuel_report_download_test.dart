import 'dart:convert';
import 'dart:typed_data';

import 'package:clock/clock.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kipl_projectos/core/auth/auth_provider.dart';
import 'package:kipl_projectos/core/auth/user_model.dart';
import 'package:kipl_projectos/core/sync/sync_service.dart';
import 'package:kipl_projectos/features/fleet/diesel_provider.dart';
import 'package:kipl_projectos/features/fleet/screens/diesel_screen.dart';
import 'package:kipl_projectos/features/fleet/widgets/fuel_report_sheet.dart';
import 'package:kipl_projectos/shared/theme/app_theme.dart';

import 'support/platform_mocks.dart';

const _link = 'https://api.example.test/api/v1/fuel/report/file?projectId=p1&month=2026-11&fuel=diesel&uid=u1&exp=1&sig=abc';

/// Answers the report-link request; every other request fails.
class _Server implements HttpClientAdapter {
  _Server(this.status, this.body);
  final int status;
  final Map<String, dynamic> body;
  final List<RequestOptions> asked = [];

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<Uint8List>? requestStream, Future<void>? cancel) async {
    if (!options.path.endsWith('/fuel/report/link')) {
      throw DioException.connectionError(requestOptions: options, reason: 'not this test');
    }
    asked.add(options);
    return ResponseBody.fromString(jsonEncode(body), status, headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    });
  }

  @override
  void close({bool force = false}) {}
}

/// The register already loaded; the report link as the test sets it.
class _Register extends DieselNotifier {
  _Register(Ref ref, {super.fuelType, this.link = (url: _link, error: null)})
      : super(Dio(), 'p1', 'Site Supervisor', ref.watch(syncServiceProvider.notifier));
  final ({String? url, String? error}) link;
  final List<String> asked = [];

  @override
  Future<void> init() async => state = DieselState(fuelType: fuelType, stockNow: 900, warnings: const []);

  @override
  Future<({String? url, String? error})> reportLink(String month) async {
    asked.add(month);
    return link;
  }
}

void main() {
  group('the months a report can be had for', () {
    test('this month so far and the eleven before it, newest first', () {
      final months = reportMonths(DateTime(2026, 12, 31));
      expect(months.length, 12);
      expect(months.first, '2026-12');
      expect(months.last, '2026-01');
      expect(reportMonths(DateTime(2027, 1, 5)).take(2), ['2027-01', '2026-12']);
    });

    test('the running month is marked as so far', () {
      final now = DateTime(2026, 12, 31);
      expect(reportMonthLabel('2026-12', now), 'December 2026 (so far)');
      expect(reportMonthLabel('2026-11', now), 'November 2026');
    });
  });

  group('asking the server for a report link', () {
    setUp(installPlatformMocks);

    DieselNotifier notifier(_Server server, {String fuel = 'diesel'}) {
      final dio = Dio(BaseOptions(baseUrl: 'https://api.example.test/api/v1'))..httpClientAdapter = server;
      return DieselNotifier(dio, 'p1', 'Site Supervisor', SyncService(Dio(), const FlutterSecureStorage(), 'u1'), fuelType: fuel);
    }

    test('names the project, the month and the fuel, and hands back the link', () async {
      final server = _Server(200, {'url': _link, 'expiresAt': '2026-12-31T07:00:00.000Z', 'fileName': 'KIPL-petrol-report-2026-11.pdf'});
      final link = await notifier(server, fuel: 'petrol').reportLink('2026-11');
      expect(link, (url: _link, error: null));
      expect(server.asked.single.queryParameters, {'projectId': 'p1', 'month': '2026-11', 'fuel': 'petrol'});
    });

    test("joins the link's path to the address the app reaches the API at, not the server's idea of its own", () async {
      final server = _Server(200, {
        'url': 'http://localhost:3000/api/v1/fuel/report/file?month=2026-11&sig=abc',
        'path': 'fuel/report/file?month=2026-11&sig=abc',
      });
      final link = await notifier(server).reportLink('2026-11');
      expect(link.url, 'https://api.example.test/api/v1/fuel/report/file?month=2026-11&sig=abc');
    });

    test("says why there is no link, in the server's words", () async {
      final link = await notifier(_Server(400, {'message': 'That month has not started yet'})).reportLink('2027-02');
      expect(link, (url: null, error: 'That month has not started yet'));
    });
  });

  group('downloading the monthly report from the register', () {
    setUp(installPlatformMocks);

    const supervisor = UserModel(id: 'u1', name: 'Site Supervisor', email: 's@kipl.com', role: 'supervisor', projectId: 'p1');
    final opened = <Uri>[];
    setUp(opened.clear);

    Future<_Register> open(WidgetTester t, {String fuel = 'diesel', ({String? url, String? error})? link, bool browser = true}) async {
      late _Register register;
      t.view.physicalSize = const Size(390, 844);
      t.view.devicePixelRatio = 1.0;
      addTearDown(t.view.reset);
      await t.pumpWidget(ProviderScope(
        overrides: [
          currentUserProvider.overrideWith((ref) => supervisor),
          (fuel == 'petrol' ? petrolProvider : dieselProvider).overrideWith(
              (ref) => register = _Register(ref, fuelType: fuel, link: link ?? (url: _link, error: null))),
          externalUrlOpenerProvider.overrideWithValue((uri) async {
            opened.add(uri);
            return browser;
          }),
        ],
        child: MaterialApp(theme: AppTheme.dark, debugShowCheckedModeBanner: false, home: DieselScreen(fuelType: fuel)),
      ));
      await t.pump(const Duration(milliseconds: 400));
      await t.tap(find.byKey(const ValueKey('monthlyReport')));
      await t.pumpAndSettle();
      return register;
    }

    testWidgets('pick a month, and the phone’s browser downloads its PDF', (t) async {
      await withClock(Clock.fixed(DateTime(2026, 12, 31, 10)), () async {
        final register = await open(t);
        expect(find.text('Diesel monthly report'), findsOneWidget);
        expect(find.textContaining('the pump account'), findsOneWidget);
        expect(find.text('December 2026 (so far)'), findsOneWidget);
        await t.tap(find.byKey(const ValueKey('reportMonth')));
        await t.pumpAndSettle();
        await t.tap(find.text('November 2026').last);
        await t.pumpAndSettle();
        await t.tap(find.byKey(const ValueKey('downloadReport')));
        await t.pumpAndSettle();
        expect(register.asked, ['2026-11']);
        expect(opened.single.toString(), _link);
        // The sheet closes and says where the file goes.
        expect(find.text('Diesel monthly report'), findsNothing);
        expect(find.textContaining('Downloading the November 2026 report'), findsOneWidget);
      });
    });

    testWidgets("keeps the sheet open with the server's reason when there is no link", (t) async {
      await withClock(Clock.fixed(DateTime(2026, 12, 31, 10)), () async {
        await open(t, link: (url: null, error: 'Not assigned to this project'));
        await t.tap(find.byKey(const ValueKey('downloadReport')));
        await t.pumpAndSettle();
        expect(opened, isEmpty);
        expect(find.text('Not assigned to this project'), findsOneWidget);
        expect(find.text('Diesel monthly report'), findsOneWidget);
      });
    });

    testWidgets('says so when no browser takes the link', (t) async {
      await withClock(Clock.fixed(DateTime(2026, 12, 31, 10)), () async {
        await open(t, browser: false);
        await t.tap(find.byKey(const ValueKey('downloadReport')));
        await t.pumpAndSettle();
        expect(find.textContaining('No browser opened the report'), findsOneWidget);
      });
    });

    testWidgets('the petrol register downloads the petrol report, which has no pump account', (t) async {
      await withClock(Clock.fixed(DateTime(2026, 12, 31, 10)), () async {
        final register = await open(t, fuel: 'petrol');
        expect(find.text('Petrol monthly report'), findsOneWidget);
        expect(find.textContaining('the pump account'), findsNothing);
        await t.tap(find.byKey(const ValueKey('downloadReport')));
        await t.pumpAndSettle();
        expect(register.fuelType, 'petrol');
        expect(register.asked, ['2026-12']);
      });
    });
  });
}
