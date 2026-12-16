import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kipl_projectos/core/auth/auth_provider.dart';
import 'package:kipl_projectos/core/auth/user_model.dart';
import 'package:kipl_projectos/core/sync/sync_service.dart';
import 'package:kipl_projectos/features/fleet/diesel_provider.dart';
import 'package:kipl_projectos/features/fleet/screens/diesel_screen.dart';
import 'package:kipl_projectos/features/fleet/widgets/fuel_register_picker.dart';
import 'package:kipl_projectos/shared/theme/app_theme.dart';

import 'support/platform_mocks.dart';

class _SeededPetrol extends DieselNotifier {
  _SeededPetrol(super.dio, super.projectId, super.userName, super.sync, this._seed)
      : super(fuelType: 'petrol');

  final DieselState _seed;

  @override
  Future<void> init() async => state = _seed;

  @override
  Future<bool> submit(Map<String, dynamic> payload) {
    _sent.add(payload);
    return super.submit(payload);
  }
}

final _sent = <Map<String, dynamic>>[];

const _petrolState = DieselState(
  fuelType: 'petrol',
  machines: [
    FuelMachine(
      id: 'cutter',
      name: 'Honda Concrete Cutter',
      operator: 'Fayaz Ahmad',
      fuelType: 'petrol',
      meterUnit: 'hours',
    ),
    FuelMachine(
      id: 'bike',
      name: 'Suhail Field Bike JK01',
      staff: true,
      ownerName: 'Suhail',
      operator: 'Suhail',
      fuelType: 'petrol',
      meterUnit: 'km',
    ),
  ],
  entries: [
    FuelEntryRow(
      id: 'p3',
      entryType: 'issue',
      fuelType: 'petrol',
      date: '2026-12-12',
      litres: 5,
      balance: 28,
      machineId: 'bike',
      operator: 'Suhail',
    ),
    FuelEntryRow(
      id: 'p2',
      entryType: 'issue',
      fuelType: 'petrol',
      date: '2026-12-05',
      litres: 10,
      balance: 33,
      machineId: 'cutter',
      operator: 'Fayaz Ahmad',
      meterReading: 120.0,
    ),
    FuelEntryRow(
      id: 'p1',
      entryType: 'receipt',
      fuelType: 'petrol',
      date: '2026-12-04',
      litres: 40,
      balance: 43,
      supplier: 'Nishat Service Station',
    ),
  ],
  machineUse: [
    MachineUse(
      machineId: 'cutter',
      name: 'Honda Concrete Cutter',
      fuelType: 'petrol',
      litres: 22,
      fills: 2,
      rate: 3.7,
      rateBasis: 'from meter readings',
    ),
    MachineUse(
      machineId: 'bike',
      name: 'Suhail Field Bike JK01',
      staff: true,
      ownerName: 'Suhail',
      operator: 'Suhail',
      fuelType: 'petrol',
      litres: 5,
      fills: 1,
      unit: 'km',
    ),
  ],
  stockNow: 28,
  openingStock: 0,
  receivedThisMonth: 40,
  issuedThisMonth: 27,
  staffByPerson: {'Suhail': 5},
  dailyAverage: 1.9,
  daysOfCover: 14.7,
  coverWindowDays: 14,
  today: '2026-12-16',
);

void main() {
  group('petrol register isolation & helpers', () {
    test('petrol copy and labels switch away from diesel', () {
      expect(coverLevelLabel(CoverLevel.low, fuel: 'petrol'), 'Buy petrol now');
      expect(
        coverText(windowDays: 14, today: '2026-12-16', fuel: 'petrol'),
        'No petrol issued in the last 14 days, so no rate to go on',
      );
      expect(
        describeWarnings([
          {'kind': 'unpriced_receipts', 'fuelType': 'petrol', 'count': 1, 'litres': 20},
        ], fuel: 'petrol'),
        ['1 purchase this month (20 L) without a rate. Enter the rate on the website so the petrol can be costed.'],
      );
    });

    test('parseRegister separates diesel and petrol machines, entries, warnings, and pump', () {
      final mixedApi = {
        'today': '2026-12-16',
        'machines': [
          {'id': 'd1', 'name': 'Komatsu PC210 excavator', 'ownership': 'owned', 'fuelType': 'diesel', 'meterUnit': 'hours'},
          {'id': 'p1', 'name': 'Honda Concrete Cutter', 'ownership': 'owned', 'operator': 'Fayaz', 'fuelType': 'petrol', 'meterUnit': 'hours'},
          {'id': 'p2', 'name': 'Suhail Bike', 'ownership': 'staff', 'ownerName': 'Suhail', 'fuelType': 'petrol', 'meterUnit': 'km'},
        ],
        'entries': [
          {'id': 'ed1', 'entryType': 'issue', 'fuelType': 'diesel', 'date': '2026-12-05', 'litres': 100, 'balance': 400, 'machineId': 'd1'},
          {'id': 'ep1', 'entryType': 'receipt', 'fuelType': 'petrol', 'date': '2026-12-04', 'litres': 40, 'balance': 55, 'supplier': 'Nishat Service Station'},
          {'id': 'ep2', 'entryType': 'issue', 'fuelType': 'petrol', 'date': '2026-12-10', 'litres': 22, 'balance': 33, 'machineId': 'p1', 'meterReading': 126.0},
          {'id': 'ep3', 'entryType': 'issue', 'fuelType': 'petrol', 'date': '2026-12-12', 'litres': 5, 'balance': 28, 'machineId': 'p2'},
        ],
        'pump': {
          'supplier': {'id': 'hfs', 'name': 'Hazratbal Filling Station', 'rate': 96.42},
          'paid': 500000,
          'taken': 100000,
          'litresTaken': 1000,
          'balance': 400000,
        },
        'summary': {
          'stock': {
            'diesel': {'opening': 500, 'now': 400},
            'petrol': {'opening': 0, 'now': 28},
          },
          'totals': {
            'diesel': {'received': 0, 'issued': 100},
            'petrol': {'received': 40, 'issued': 27},
          },
          'machines': [
            {'machineId': 'd1', 'name': 'Komatsu PC210 excavator', 'ownership': 'owned', 'fuelType': 'diesel', 'litres': 100, 'fills': 1},
            {'machineId': 'p1', 'name': 'Honda Concrete Cutter', 'ownership': 'owned', 'fuelType': 'petrol', 'litres': 22, 'fills': 2, 'meterRate': 3.7},
            {'machineId': 'p2', 'name': 'Suhail Bike', 'ownership': 'staff', 'ownerName': 'Suhail', 'fuelType': 'petrol', 'litres': 5, 'fills': 1, 'meterUnit': 'km'},
          ],
          'warnings': [
            {'kind': 'negative_stock', 'fuelType': 'diesel', 'date': '2026-12-01', 'balance': -10},
            {'kind': 'unpriced_receipts', 'fuelType': 'petrol', 'count': 1, 'litres': 40},
            {'kind': 'unlisted_machine', 'logbookMachine': 'Tipper', 'litres': 12},
          ],
          'cover': {
            'diesel': {'dailyAverage': 100, 'daysOfCover': 4, 'windowDays': 1},
            'petrol': {'dailyAverage': 1.9, 'daysOfCover': 14.7, 'windowDays': 14},
          },
        },
      };

      final petrol = parseRegister(mixedApi, fuel: 'petrol');
      expect(petrol.fuelType, 'petrol');
      expect(petrol.stockNow, 28);
      expect(petrol.receivedThisMonth, 40);
      expect(petrol.issuedThisMonth, 27);
      expect(petrol.machines.map((m) => m.name).toList(), ['Honda Concrete Cutter', 'Suhail Bike']);
      expect(petrol.entries.map((e) => e.id).toList(), ['ep3', 'ep2', 'ep1']);
      expect(petrol.staffByPerson, {'Suhail': 5});
      expect(petrol.hiredByFirm, isEmpty);
      expect(petrol.pump, isNull);
      expect(petrol.warnings, [
        '1 purchase this month (40 L) without a rate. Enter the rate on the website so the petrol can be costed.',
      ]);

      final diesel = parseRegister(mixedApi, fuel: 'diesel');
      expect(diesel.fuelType, 'diesel');
      expect(diesel.stockNow, 400);
      expect(diesel.machines.map((m) => m.name).toList(), ['Komatsu PC210 excavator']);
      expect(diesel.entries.map((e) => e.id).toList(), ['ed1']);
      expect(diesel.staffByPerson, isEmpty);
      expect(diesel.pump?.supplierName, 'Hazratbal Filling Station');
      expect(diesel.warnings, [
        'Stock goes below zero (-10 L) on 2026-12-01. A purchase is missing or an issue is wrong.',
        '12 L went to "Tipper", which is not on the machine list.',
      ]);
    });
  });

  group('petrol register screen', () {
    setUp(installPlatformMocks);

    const supervisor = UserModel(
      id: 'u1',
      name: 'Site Supervisor',
      email: 's@kipl.com',
      role: 'supervisor',
      projectId: 'p1',
    );

    Widget app() => ProviderScope(
          overrides: [
            currentUserProvider.overrideWith((ref) => supervisor),
            petrolProvider.overrideWith((ref) => _SeededPetrol(
                  Dio(),
                  'p1',
                  'Site Supervisor',
                  ref.watch(syncServiceProvider.notifier),
                  _petrolState,
                )),
          ],
          child: MaterialApp(
            theme: AppTheme.dark,
            debugShowCheckedModeBanner: false,
            home: const DieselScreen(fuelType: 'petrol'),
          ),
        );

    Future<void> settle(WidgetTester tester, Widget widget, {double textScale = 1.0}) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
          child: widget,
        ),
      ));
      await tester.pump(const Duration(milliseconds: 400));
    }

    final vertical =
        find.byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down).first;
    Future<void> scrollTo(WidgetTester tester, Finder finder) =>
        tester.scrollUntilVisible(finder, 200, scrollable: vertical);
    bool fieldHolds(WidgetTester tester, String text) =>
        tester.widgetList<EditableText>(find.byType(EditableText)).any((e) => e.controller.text == text);

    testWidgets('shows Petrol register title, petrol machines, and submits petrol fuelType', (t) async {
      _sent.clear();
      await settle(t, app());
      expect(find.text('Petrol register'), findsOneWidget);
      expect(find.text('Petrol in stock'), findsOneWidget);
      await t.tap(find.text('Honda Concrete Cutter'));
      await t.pumpAndSettle();
      await scrollTo(t, find.text('Litres'));
      await t.enterText(
        find.byWidgetPredicate((w) => w is TextField && w.decoration?.hintText == 'e.g. 200'),
        '10',
      );
      await scrollTo(t, find.text('Hour meter (hours)'));
      await t.enterText(
        find.byWidgetPredicate((w) => w is TextField && w.decoration?.hintText == 'e.g. 7644.5'),
        '120',
      );
      await scrollTo(t, find.text('Save issue'));
      await t.tap(find.text('Save issue'));
      await t.pumpAndSettle();
      expect(_sent.single, containsPair('fuelType', 'petrol'));
      expect(_sent.single, containsPair('machineId', 'cutter'));
    });

    testWidgets('petrol purchase does not prefill Hazratbal Filling Station or diesel rate', (t) async {
      await settle(t, app());
      await t.tap(find.text('Purchase'));
      await t.pumpAndSettle();
      await scrollTo(t, find.text('Pump or supplier'));
      expect(fieldHolds(t, 'Hazratbal Filling Station'), isFalse);
      expect(fieldHolds(t, '96.42'), isFalse);
    });

    testWidgets('stock tab shows PETROL IN STOCK, staff bike allowance, and hides pump account', (t) async {
      await settle(t, app());
      await t.tap(find.text('Stock'));
      await t.pumpAndSettle();
      expect(find.text('PETROL IN STOCK'), findsOneWidget);
      expect(find.text('28 L'), findsWidgets);
      expect(find.text('Pump account'), findsNothing);
      await scrollTo(t, find.textContaining('given to Suhail this month'));
      expect(
        find.text('5 L given to Suhail this month for their own vehicle: a staff allowance, not machine work.'),
        findsOneWidget,
      );
    });

    testWidgets('200% system text renders cleanly', (t) async {
      await settle(t, app(), textScale: 2.0);
      expect(find.text('Petrol register'), findsOneWidget);
    });

    testWidgets('fuel register picker navigates to /petrol', (t) async {
      final router = GoRouter(
        initialLocation: '/',
        routes: [
          GoRoute(
            path: '/',
            builder: (context, _) => Scaffold(
              body: Center(
                child: FilledButton(
                  onPressed: () => showFuelRegisterPicker(context),
                  child: const Text('Open fuel'),
                ),
              ),
            ),
          ),
          GoRoute(
            path: '/diesel',
            builder: (_, __) => const Scaffold(body: Text('Route: diesel')),
          ),
          GoRoute(
            path: '/petrol',
            builder: (_, __) => const Scaffold(body: Text('Route: petrol')),
          ),
        ],
      );
      addTearDown(router.dispose);
      await settle(t, MaterialApp.router(routerConfig: router));
      await t.tap(find.text('Open fuel'));
      await t.pumpAndSettle();
      expect(find.text('Fuel registers'), findsOneWidget);
      expect(find.text('Diesel register'), findsOneWidget);
      expect(find.text('Petrol register'), findsOneWidget);
      await t.tap(find.text('Petrol register'));
      await t.pumpAndSettle();
      expect(find.text('Route: petrol'), findsOneWidget);
    });
  });
}
