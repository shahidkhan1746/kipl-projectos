import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kipl_projectos/core/auth/auth_provider.dart';
import 'package:kipl_projectos/core/auth/user_model.dart';
import 'package:kipl_projectos/core/sync/sync_service.dart';
import 'package:kipl_projectos/features/fleet/diesel_provider.dart';
import 'package:kipl_projectos/features/fleet/screens/diesel_screen.dart';
import 'package:kipl_projectos/shared/theme/app_theme.dart';

import 'support/platform_mocks.dart';

class _SeededDiesel extends DieselNotifier {
  _SeededDiesel(super.dio, super.projectId, super.userName, super.sync, this._seed);
  final DieselState _seed;
  @override
  Future<void> init() async => state = _seed;

  @override
  Future<bool> submit(Map<String, dynamic> payload) {
    _sent.add(payload);
    return super.submit(payload);
  }

  @override
  Future<bool> recordPayment({
    required String date,
    required double amount,
    String? mode,
    String? reference,
    String? remarks,
    String? receiptPath,
    String? supplierId,
    String? requestKey,
  }) async {
    _paid.add({'date': date, 'amount': amount, 'mode': mode, 'reference': reference, 'remarks': remarks, 'receiptPath': receiptPath, 'supplierId': supplierId, 'requestKey': requestKey});
    return true;
  }
}

/// Payments the form saved, newest last.
final _paid = <Map<String, dynamic>>[];

/// What the form sent, newest last.
final _sent = <Map<String, dynamic>>[];

/// The Dal Lake register as the spreadsheet left it on 23 Nov 2026.
const _register = DieselState(
  machines: [
    FuelMachine(id: 'pc210', name: 'Komatsu PC210 excavator', operator: 'Rinku'),
    FuelMachine(id: 'jcb', name: 'JCB 3DX backhoe loader', operator: 'Yasir'),
    FuelMachine(id: 'dg', name: 'Mahindra Powerol DG set', meterMinutes: true),
    FuelMachine(id: 'sany', name: 'Sany excavator', hired: true, ownerName: 'Wani Infra'),
    FuelMachine(id: 'roller', name: 'Road roller', hired: true, ownerName: 'Wani Infra'),
    FuelMachine(id: 'car', name: "Rinku's car", staff: true, ownerName: 'Rinku', operator: 'Rinku', meterUnit: 'km'),
    FuelMachine(id: 'tipper', name: 'Tipper', meterUnit: 'km'),
  ],
  entries: [
    FuelEntryRow(id: 'e9', entryType: 'issue', date: '2026-11-23', litres: 50, balance: 300, machineId: 'jcb', operator: 'Yasir'),
    FuelEntryRow(id: 'e8', entryType: 'issue', date: '2026-11-23', litres: 50, balance: 350, machineId: 'roller'),
    FuelEntryRow(id: 'e7', entryType: 'issue', date: '2026-11-22', litres: 200, balance: 400, machineId: 'sany'),
    FuelEntryRow(id: 'e6', entryType: 'receipt', date: '2026-11-22', litres: 600, balance: 820),
  ],
  machineUse: [
    MachineUse(machineId: 'pc210', name: 'Komatsu PC210 excavator', litres: 400, fills: 2, rateBasis: 'record the hour meter at each fill'),
    MachineUse(machineId: 'jcb', name: 'JCB 3DX backhoe loader', litres: 70, fills: 2, rate: 6.4, rateBasis: 'from meter readings'),
    MachineUse(machineId: 'sany', name: 'Sany excavator', hired: true, ownerName: 'Wani Infra', litres: 200, fills: 1, rateBasis: 'record the hour meter at each fill'),
  ],
  stockNow: 300,
  openingStock: 0,
  receivedThisMonth: 1000,
  issuedThisMonth: 720,
  hiredByFirm: {'Wani Infra': 250},
  staffByPerson: {'Rinku': 20},
  warnings: ['Komatsu PC210 excavator: no meter reading at any fill, so its consumption cannot be checked.'],
  dailyAverage: 180,
  daysOfCover: 1.7,
  coverWindowDays: 4,
  today: '2026-11-24',
  pump: _pump,
);

/// The Hazratbal Filling Station account as its sheet stood on 25 Nov 2026.
const _pump = PumpSummary(
  supplierName: 'Hazratbal Filling Station',
  rate: 96.42,
  paid: 736229,
  taken: 294081,
  litresTaken: 3050,
  balance: 442148,
  balanceLitres: 4585,
  daysCovered: 44.6,
  lastPaymentDate: '2026-11-25',
  lastPaymentAmount: 500000,
  lastPaymentMode: 'NEFT',
  lastPaymentReference: '814629437',
  payments: 4,
);

void main() {
  group('diesel register data', () {
    test('litres read the Indian way', () {
      expect(litresLabel(300), '300 L');
      expect(litresLabel(1234.5), '1,234.5 L');
      expect(litresLabel(1234567), '12,34,567 L');
      expect(litresLabel(-20), '-20 L');
    });

    test('a machine use says where its burn figure came from', () {
      final meter = MachineUse.fromJson({'machineId': 'j', 'name': 'JCB', 'litres': '70', 'fills': 2, 'meterRate': 6.4, 'meterUnit': 'hours'});
      expect(meter.rate, 6.4);
      expect(meter.rateBasis, 'from meter readings');
      final none = MachineUse.fromJson({'machineId': 'p', 'name': 'PC210', 'litres': 400, 'fills': 2, 'meterUnit': 'hours'});
      expect(none.rate, isNull);
      expect(none.rateBasis, 'record the hour meter at each fill');
      // A tipper reads in km per litre, its mileage, never litres per hour.
      final tipper = MachineUse.fromJson({'machineId': 't', 'name': 'Tipper', 'litres': 130, 'fills': 2, 'meterRate': 0.29, 'kmPerLitre': 3.5, 'meterUnit': 'km'});
      expect([tipper.rate, tipper.rateLabel, tipper.rateBasis], [3.5, '3.5 km/L', 'mileage from the odometer']);
      final logged = MachineUse.fromJson({'machineId': 't', 'name': 'Tipper', 'litres': 130, 'fills': 2, 'logbookRate': 0.13, 'logbookKmPerLitre': 7.54, 'meterUnit': 'km'});
      expect([logged.rateLabel, logged.rateBasis], ['7.54 km/L', 'from logbook km, if every day is logged']);
      expect(meter.rateLabel, '6.4 L/hr');
      final once = MachineUse.fromJson({'machineId': 't', 'name': 'Tipper', 'litres': 60, 'fills': 1, 'fillsWithoutMeter': 0, 'meterUnit': 'km'});
      expect([once.rateLabel, once.rateBasis], [null, 'one odometer reading so far; the next gives the mileage']);
    });

    test('register lines parse the API, including decimals sent as text', () {
      final row = FuelEntryRow.fromJson({'id': 'x', 'entryType': 'issue', 'date': '2026-11-22', 'litres': '200.00', 'balance': 400, 'fleetLogId': 'log1'});
      expect(row.litres, 200);
      expect(row.isOut, isTrue);
      expect(row.fromLogbook, isTrue);
      final machine = FuelMachine.fromJson({'id': 's', 'name': 'Sany excavator', 'ownership': 'hired', 'ownerName': 'Wani Infra'});
      expect(machine.subtitle, 'Hired · Wani Infra');
    });

    test('reads the register exactly as the API sends it', () {
      // Captured from GET /fuel on a local server loaded with the Dal Lake
      // opening register: the contract between the server and this app.
      final api = jsonDecode(File('test/fixtures/fuel_register_api.json').readAsStringSync()) as Map<String, dynamic>;
      final state = parseRegister(api);
      // Stock now runs to today, so it includes the 600 L bought on 25 Nov.
      expect(state.stockNow, 900);
      expect(state.receivedThisMonth, 1000);
      expect(state.issuedThisMonth, 720);
      expect(state.machines.map((m) => m.name), containsAll(['Komatsu PC210 excavator', 'Sany excavator', 'Road roller']));
      expect(state.machines.firstWhere((m) => m.name == 'Sany excavator').subtitle, 'Hired · Wani Infra');
      expect(state.machines.firstWhere((m) => m.name == 'Komatsu PC210 excavator').subtitle, 'Own · Rinku');
      // Only the DG set's panel reads hours and minutes; the excavators read decimal hours.
      expect({for (final m in state.machines) m.name: m.meterKind}, {
        'JCB 3DX backhoe loader': 'hours',
        'Komatsu PC210 excavator': 'hours',
        'Mahindra Powerol DG set': 'hm',
        'Road roller': 'hours',
        'Sany excavator': 'hours',
      });
      expect(state.entries.first.date, '2026-11-23');
      expect(state.entries.first.balance, 300);
      expect(state.entries.last.entryType, 'adjustment');
      expect(state.hiredByFirm, {'Wani Infra': 250});
      // 720 L issued over the 7 days since the register began: 102.9 L a day,
      // so the 900 L in the tank lasts about 8.7 days.
      expect([state.dailyAverage, state.daysOfCover, state.coverWindowDays, state.today], [102.9, 8.7, 7, '2026-11-26']);
      expect(coverLevel(state.daysOfCover), CoverLevel.good);
      // The pump account from the HFS sheet: 7,36,229 paid, 3,050 L taken, 4,42,148 left.
      final pump = state.pump!;
      expect([pump.supplierName, pump.rate, pump.paid, pump.taken, pump.litresTaken, pump.balance, pump.balanceLitres, pump.payments],
          ['Hazratbal Filling Station', 96.42, 736229, 294081, 3050, 442148, 4585, 4]);
      expect([pump.lastPaymentAmount, pump.lastPaymentMode, pump.lastPaymentReference], [500000, 'NEFT', '814629437']);
      expect(pump.warning, isNull);
      expect(state.machineUse.firstWhere((m) => m.name == 'Komatsu PC210 excavator').litres, 400);
      // The purchases are priced from the pump's sheet now, so only the meter warning is left.
      expect(state.warnings, [startsWith('No meter reading at any fill for ')]);
    });

    test('the dial bands days of diesel left: low under 2, watch under 4', () {
      expect([coverLevel(1.7), coverLevel(3.9), coverLevel(4), coverLevel(null)],
          [CoverLevel.low, CoverLevel.watch, CoverLevel.good, CoverLevel.unknown]);
      expect(coverLevelLabel(CoverLevel.low), 'Buy diesel now');
    });

    test('says how long the stock lasts and roughly when it runs out, as the website does', () {
      expect(coverText(dailyAverage: 180, daysOfCover: 1.7, windowDays: 4, today: '2026-11-24'),
          'About 1.7 days at 180 L a day: runs out around 25 Nov');
      expect(coverText(dailyAverage: 50, daysOfCover: 9, windowDays: 14, today: '2026-12-28'),
          'About 9 days at 50 L a day: runs out around 6 Jan');
      expect(coverText(windowDays: 14, today: '2026-12-31'), 'No diesel issued in the last 14 days, so no rate to go on');
      expect(coverText(), 'Nothing recorded yet');
    });

    test('money reads the Indian way, and the advance is put in days', () {
      expect(rupeesLabel(442148), '₹4,42,148');
      expect(rupeesLabel(-36229), '−₹36,229');
      expect(rupeesLabel(500000), '₹5,00,000');
      expect(pumpStatusText(_pump), 'About 4,585 L of diesel paid for: about 44 days at the recent rate.');
      const low = PumpSummary(supplierName: 'HFS', rate: 96.42, paid: 50000, taken: 0, litresTaken: 0, balance: 50000, balanceLitres: 518, daysCovered: 3.6, warning: 'low');
      expect(pumpStatusText(low), 'About 518 L of diesel paid for: only 3.6 days at the recent rate. Top up the advance.');
      const owed = PumpSummary(supplierName: 'HFS', rate: 96.42, paid: 0, taken: 36229, litresTaken: 375.7, balance: -36229, balanceLitres: 0, warning: 'overdrawn');
      expect(pumpStatusText(owed), 'More diesel taken than paid for: ₹36,229 owed to HFS. Pay before the next delivery.');
      expect(PumpSummary.fromJson(null), isNull);
      expect(_pump.unused, closeTo(0.6006, 0.001));
    });

    test('a staff member\'s own vehicle is an allowance, kept apart from the machines', () {
      final car = FuelMachine.fromJson({'id': 'c', 'name': "Rinku's car", 'ownership': 'staff', 'ownerName': 'Rinku', 'operator': 'Rinku', 'meterUnit': 'km'});
      expect([car.staff, car.hired, car.subtitle], [true, false, 'Staff allowance · Rinku']);
      final use = MachineUse.fromJson({'machineId': 'c', 'name': "Rinku's car", 'ownership': 'staff', 'litres': 20, 'fills': 2, 'meterUnit': 'km'});
      expect(use.staff, isTrue);
      final state = parseRegister({
        'summary': {
          'staff': [
            {'person': 'Rinku', 'litres': '20.00', 'fills': 2, 'cost': 1928.4, 'vehicles': ["Rinku's car"]},
          ],
        },
      });
      expect(state.staffByPerson, {'Rinku': 20});
    });

    test('the DG panel reads hours and minutes, to the minute', () {
      expect(joinHours(1094, 48), 1094.8);
      expect(splitHours(1094.8), (1094, 48));
      for (var m = 0; m < 60; m++) {
        expect(splitHours(joinHours(1094, m)), (1094, m));
      }
      expect(meterLabel(1094.8, km: false, minutes: true), '1094 h 48 min');
      expect(meterLabel(41445, km: true), '41445 km');
      expect(meterLabel(41445, km: null), '41445');
      expect(describeWarnings([
        {'kind': 'meter_backwards', 'name': 'DG set', 'date': '2026-12-05', 'reading': 1094.5, 'previous': '1094.80', 'meterUnit': 'hours', 'meterMinutes': true},
      ]), ['DG set: meter reads 1094 h 30 min on 2026-12-05, lower than 1094 h 48 min before it.']);
    });

    test("the excavators' hour meters read decimal hours, 7644.5, never minutes", () {
      expect(meterLabel(7644.5, km: false), '7644.5 h');
      expect(meterLabel(7644, km: false), '7644 h');
      expect(describeWarnings([
        {'kind': 'meter_backwards', 'name': 'Komatsu', 'date': '2026-12-05', 'reading': 7640, 'previous': '7644.50', 'meterUnit': 'hours', 'meterMinutes': false},
      ]), ['Komatsu: meter reads 7640 h on 2026-12-05, lower than 7644.5 h before it.']);
      final dg = FuelMachine.fromJson({'id': 'dg', 'name': 'DG set', 'meterUnit': 'hours', 'meterMinutes': true});
      final pc = FuelMachine.fromJson({'id': 'pc', 'name': 'Komatsu', 'meterUnit': 'hours', 'meterMinutes': false});
      // The previous server sends no setting: the name decides, so the DG set is never taken for decimal hours.
      final old = FuelMachine.fromJson({'id': 'x', 'name': 'JCB', 'meterUnit': 'hours'});
      final oldDg = FuelMachine.fromJson({'id': 'y', 'name': 'Mahindra Powerol DG set', 'kind': 'DG set', 'meterUnit': 'hours'});
      final tip = FuelMachine.fromJson({'id': 't', 'name': 'Tipper', 'meterUnit': 'km', 'meterMinutes': true});
      // A setting, once there, wins over the name.
      final dgOff = FuelMachine.fromJson({'id': 'z', 'name': 'DG set', 'meterUnit': 'hours', 'meterMinutes': false});
      expect([dg.meterKind, pc.meterKind, old.meterKind, oldDg.meterKind, tip.meterKind, dgOff.meterKind], ['hm', 'hours', 'hours', 'hm', 'km', 'hours']);
      expect(describeWarnings([
        {'kind': 'meter_backwards', 'name': 'DG set', 'date': '2026-12-05', 'reading': 1094.5, 'previous': 1094.8, 'meterUnit': 'hours'},
      ]), ['DG set: meter reads 1094 h 30 min on 2026-12-05, lower than 1094 h 48 min before it.']);
    });

    test('warnings are put in words', () {
      expect(describeWarnings([
        {'kind': 'negative_stock', 'fuelType': 'diesel', 'date': '2026-11-22', 'balance': -20},
        {'kind': 'unlisted_machine', 'logbookMachine': 'Tipper', 'litres': 5},
      ]), [
        'Stock goes below zero (-20 L) on 2026-11-22. A purchase is missing or an issue is wrong.',
        '5 L went to "Tipper", which is not on the machine list.',
      ]);
    });
  });

  group('diesel register screen', () {
    setUp(installPlatformMocks);

    const supervisor = UserModel(id: 'u1', name: 'Site Supervisor', email: 's@kipl.com', role: 'supervisor', projectId: 'p1');
    const viewer = UserModel(id: 'u2', name: 'Accounts', email: 'a@kipl.com', role: 'accounts', projectId: 'p1');

    Widget app({UserModel user = supervisor}) => ProviderScope(
          overrides: [
            currentUserProvider.overrideWith((ref) => user),
            dieselProvider.overrideWith((ref) => _SeededDiesel(Dio(), 'p1', 'Site Supervisor', ref.watch(syncServiceProvider.notifier), _register)),
          ],
          child: MaterialApp(theme: AppTheme.dark, debugShowCheckedModeBanner: false, home: const DieselScreen()),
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

    /// The form is a lazy list: what is below the fold is not built until scrolled to.
    final vertical = find.byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down).first;
    Future<void> scrollTo(WidgetTester tester, Finder finder) => tester.scrollUntilVisible(finder, 200, scrollable: vertical);
    bool fieldHolds(WidgetTester tester, String text) =>
        tester.widgetList<EditableText>(find.byType(EditableText)).any((e) => e.controller.text == text);

    Future<void> snap(WidgetTester tester, String name) =>
        expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/$name.png'));

    testWidgets('picking a machine fills in its operator', (t) async {
      await settle(t, app());
      await t.tap(find.text('Komatsu PC210 excavator'));
      await t.pumpAndSettle();
      expect(find.text('Own · Rinku'), findsOneWidget);
      // Nothing typed yet, so nothing is flagged.
      expect(find.text('Enter the litres'), findsNothing);
      await snap(t, 'diesel_issue_form');
      await scrollTo(t, find.text('Operator'));
      expect(fieldHolds(t, 'Rinku'), isTrue);
    });

    testWidgets('a hired machine says whose bill to check', (t) async {
      await settle(t, app());
      await t.tap(find.text('Sany excavator'));
      await t.pumpAndSettle();
      await scrollTo(t, find.textContaining('hired from Wani Infra'));
      expect(find.textContaining('hired from Wani Infra'), findsOneWidget);
    });

    testWidgets('the meter reading is asked for unless it is marked not read', (t) async {
      await settle(t, app());
      await t.tap(find.text('JCB 3DX backhoe loader'));
      await t.pumpAndSettle();
      await scrollTo(t, find.text('Litres'));
      await t.enterText(find.byWidgetPredicate((w) => w is TextField && w.decoration?.hintText == 'e.g. 200'), '50');
      await scrollTo(t, find.text('Save issue'));
      await t.tap(find.text('Save issue'));
      await t.pumpAndSettle();
      await scrollTo(t, find.text('Enter the meter reading, or tick "Meter not read"'));
      expect(find.text('Enter the meter reading, or tick "Meter not read"'), findsOneWidget);
      // Ticking "not read" moves the question to the remarks.
      await scrollTo(t, find.text('Meter not read'));
      await t.tap(find.text('Meter not read'));
      await t.pumpAndSettle();
      await scrollTo(t, find.text('Save issue'));
      await t.tap(find.text('Save issue'));
      await t.pumpAndSettle();
      await scrollTo(t, find.text('Say why the meter was not read'));
      expect(find.text('Say why the meter was not read'), findsOneWidget);
    });

    testWidgets('the stock tab shows the balance, the burn and the hired total', (t) async {
      await settle(t, app());
      await t.tap(find.text('Stock'));
      await t.pumpAndSettle();
      // The dial: litres under the needle, days left, and how worried to be.
      expect(find.text('300 L'), findsWidgets);
      expect(find.text('1.7 days left'), findsOneWidget);
      expect(find.text('Buy diesel now'), findsOneWidget);
      expect(find.text('About 1.7 days at 180 L a day: runs out around 25\u00A0Nov'), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('300 L of diesel in stock, about 1.7 days')), findsOneWidget);
      await snap(t, 'diesel_stock');
      await scrollTo(t, find.textContaining("250 L went into Wani Infra's machines"));
      expect(find.textContaining("250 L went into Wani Infra's machines"), findsOneWidget);
      await scrollTo(t, find.textContaining('6.4 L/hr'));
      expect(find.textContaining('6.4 L/hr'), findsOneWidget);
      await snap(t, 'diesel_stock_machines');
    });

    testWidgets('a purchase starts as the usual pump at its price, paid from the advance', (t) async {
      await settle(t, app());
      await t.tap(find.text('Purchase'));
      await t.pumpAndSettle();
      await scrollTo(t, find.text('Pump or supplier'));
      expect(fieldHolds(t, 'Hazratbal Filling Station'), isTrue);
      expect(fieldHolds(t, '96.42'), isTrue);
      expect(find.text('Paid from the pump advance: ₹4,42,148 left'), findsOneWidget);
    });

    testWidgets('the stock tab shows the advance with the pump', (t) async {
      await settle(t, app());
      await t.tap(find.text('Stock'));
      await t.pumpAndSettle();
      await scrollTo(t, find.text('ADVANCE LEFT'));
      expect(find.text('₹4,42,148'), findsOneWidget);
      await scrollTo(t, find.text('Last payment'));
      expect(find.text('₹5,00,000'), findsOneWidget);
      expect(find.text('25 Nov · NEFT · 814629437'), findsOneWidget);
      await snap(t, 'diesel_pump');
    });

    testWidgets('diesel for a staff member\'s own car asks for no meter, and says it is an allowance', (t) async {
      await settle(t, app());
      await t.tap(find.text("Rinku's car"));
      await t.pumpAndSettle();
      expect(find.text('Staff allowance · Rinku'), findsOneWidget);
      await scrollTo(t, find.textContaining('own vehicle. This is diesel given as an allowance'));
      expect(find.textContaining('No meter reading is needed'), findsOneWidget);
      expect(find.byKey(const ValueKey('meter')), findsNothing);
      expect(find.byKey(const ValueKey('noMeter')), findsNothing);
      expect(fieldHolds(t, 'Rinku'), isTrue);
    });

    testWidgets('the stock tab lists diesel given to staff apart from the machines', (t) async {
      await settle(t, app());
      await t.tap(find.text('Stock'));
      await t.pumpAndSettle();
      await scrollTo(t, find.textContaining('given to Rinku this month'));
      expect(find.text('20 L given to Rinku this month for their own vehicle: a staff allowance, not machine work.'), findsOneWidget);
    });

    testWidgets('the DG set is typed as run hours and minutes, like its panel', (t) async {
      await settle(t, app());
      await t.tap(find.text('Mahindra Powerol DG set'));
      await t.pumpAndSettle();
      await scrollTo(t, find.text('Run hours'));
      expect(find.text('Run hours'), findsOneWidget);
      expect(find.text('Min'), findsOneWidget);
      await t.enterText(find.byWidgetPredicate((w) => w is TextField && w.decoration?.hintText == 'e.g. 1094'), '1094');
      await t.enterText(find.byWidgetPredicate((w) => w is TextField && w.decoration?.hintText == '48'), '75');
      await scrollTo(t, find.text('Save issue'));
      await t.tap(find.text('Save issue'));
      await t.pumpAndSettle();
      await scrollTo(t, find.text('0 to 59'));
      expect(find.text('0 to 59'), findsOneWidget);
    });

    testWidgets('switching from the DG to an odometer clears the reading', (t) async {
      await settle(t, app());
      await t.tap(find.text('Mahindra Powerol DG set'));
      await t.pumpAndSettle();
      await scrollTo(t, find.text('Run hours'));
      await t.enterText(find.byWidgetPredicate((w) => w is TextField && w.decoration?.hintText == 'e.g. 1094'), '1094');
      await t.enterText(find.byWidgetPredicate((w) => w is TextField && w.decoration?.hintText == '48'), '48');
      await scrollTo(t, find.text('Tipper'));
      await t.tap(find.text('Tipper'));
      await t.pumpAndSettle();
      await scrollTo(t, find.text('Odometer (km)'));
      expect(fieldHolds(t, '1094'), isFalse);
      expect(fieldHolds(t, '48'), isFalse);
    });

    testWidgets("an excavator's hour meter is typed as it reads, 7644.5, in one box", (t) async {
      _sent.clear();
      await settle(t, app());
      await t.tap(find.text('JCB 3DX backhoe loader'));
      await t.pumpAndSettle();
      await scrollTo(t, find.text('Hour meter (hours)'));
      expect(find.text('Run hours'), findsNothing);
      expect(find.text('Min'), findsNothing);
      final meter = find.byWidgetPredicate((w) => w is TextField && w.decoration?.hintText == 'e.g. 7644.5');
      await t.enterText(find.byWidgetPredicate((w) => w is TextField && w.decoration?.hintText == 'e.g. 200'), '40');
      await t.enterText(meter, '7644.55');
      await scrollTo(t, find.text('Save issue'));
      await t.tap(find.text('Save issue'));
      await t.pumpAndSettle();
      await scrollTo(t, find.text('One decimal at most, e.g. 7644.5'));
      expect(find.text('One decimal at most, e.g. 7644.5'), findsOneWidget);
      expect(_sent, isEmpty);
      await t.enterText(meter, '7644.5');
      await scrollTo(t, find.text('Save issue'));
      await t.tap(find.text('Save issue'));
      await t.pumpAndSettle();
      expect(_sent.single, containsPair('meterReading', 7644.5));
      expect(_sent.single, containsPair('machineId', 'jcb'));
    });

    testWidgets('switching from the DG to an excavator clears the reading too', (t) async {
      await settle(t, app());
      await t.tap(find.text('Mahindra Powerol DG set'));
      await t.pumpAndSettle();
      await scrollTo(t, find.text('Run hours'));
      await t.enterText(find.byWidgetPredicate((w) => w is TextField && w.decoration?.hintText == 'e.g. 1094'), '1094');
      // Back to the top, where the machines are.
      await t.drag(vertical, const Offset(0, 2000));
      await t.pumpAndSettle();
      await t.tap(find.text('JCB 3DX backhoe loader'));
      await t.pumpAndSettle();
      await scrollTo(t, find.text('Hour meter (hours)'));
      expect(fieldHolds(t, '1094'), isFalse);
    });

    testWidgets('a supervisor sees the pump account but cannot record a payment', (t) async {
      await settle(t, app());
      await t.tap(find.text('Stock'));
      await t.pumpAndSettle();
      await scrollTo(t, find.text('Pump account'));
      expect(find.byKey(const ValueKey('recordPayment')), findsNothing);
    });

    testWidgets('accounts record a payment to the pump, with the advance it leaves', (t) async {
      _paid.clear();
      await settle(t, app(user: viewer));
      await t.tap(find.text('Stock'));
      await t.pumpAndSettle();
      await scrollTo(t, find.byKey(const ValueKey('recordPayment')));
      await t.tap(find.byKey(const ValueKey('recordPayment')));
      await t.pumpAndSettle();
      expect(find.text('Payment to Hazratbal Filling Station'), findsOneWidget);

      // No amount: refused, nothing saved.
      await t.tap(find.text('Save payment'));
      await t.pumpAndSettle();
      expect(find.text('Enter the amount paid'), findsOneWidget);
      expect(_paid, isEmpty);

      await t.enterText(find.descendant(of: find.byKey(const ValueKey('payAmount')), matching: find.byType(TextField)), '1000000');
      await t.enterText(find.descendant(of: find.byKey(const ValueKey('payReference')), matching: find.byType(TextField)), '815394703');
      await t.pumpAndSettle();
      expect(find.text('The advance goes from ${rupeesLabel(_pump.balance)} to ${rupeesLabel(_pump.balance + 1000000)}.'), findsOneWidget);
      await t.scrollUntilVisible(find.text('Save payment'), 200,
          scrollable: find.descendant(of: find.byType(BottomSheet), matching: find.byType(Scrollable)).first);
      await t.tap(find.text('Save payment'));
      await t.pumpAndSettle();
      expect(_paid.single, containsPair('amount', 1000000.0));
      expect(_paid.single, containsPair('mode', 'NEFT'));
      expect(_paid.single, containsPair('reference', '815394703'));
      expect(_paid.single['receiptPath'], isNull);
      expect(_paid.single['requestKey'], startsWith('pay-'));
      // The sheet closes once saved.
      expect(find.text('Payment to Hazratbal Filling Station'), findsNothing);
    });

    testWidgets('people without field rights can look but not record', (t) async {
      await settle(t, app(user: viewer));
      expect(find.textContaining('only supervisors'), findsOneWidget);
      await scrollTo(t, find.text('Save issue'));
      final save = t.widget<FilledButton>(find.ancestor(of: find.text('Save issue'), matching: find.byWidgetPredicate((w) => w is FilledButton)));
      expect(save.onPressed, isNull);
    });

    testWidgets('200% system text', (t) async {
      await settle(t, app(), textScale: 2.0);
      await snap(t, 'diesel_large_text');
    });
  });

  group('petrol register', () {
    // One register on the server, both fuels in it.
    final mixed = <String, dynamic>{
      'today': '2026-12-16',
      'machines': [
        {'id': 'pc', 'name': 'PC210', 'ownership': 'owned', 'fuelType': 'diesel', 'meterUnit': 'hours', 'active': true},
        {'id': 'vib', 'name': 'Needle vibrator', 'ownership': 'owned', 'fuelType': 'petrol', 'meterUnit': 'hours', 'active': true},
      ],
      'entries': [
        {'id': 'd1', 'entryType': 'issue', 'fuelType': 'diesel', 'date': '2026-12-10', 'litres': 100, 'balance': 800, 'machineId': 'pc'},
        {'id': 'p1', 'entryType': 'receipt', 'fuelType': 'petrol', 'date': '2026-12-10', 'litres': 20, 'balance': 20, 'supplier': 'Cash, Nishat pump'},
        {'id': 'p2', 'entryType': 'issue', 'fuelType': 'petrol', 'date': '2026-12-11', 'litres': 4, 'balance': 16, 'machineId': 'vib'},
      ],
      'summary': {
        'stock': {'diesel': {'opening': 900, 'closing': 800, 'now': 800}, 'petrol': {'opening': 0, 'closing': 16, 'now': 16}},
        'totals': {'diesel': {'received': 0, 'issued': 100}, 'petrol': {'received': 20, 'issued': 4}},
        'cover': {'diesel': {'dailyAverage': 50, 'daysOfCover': 16, 'windowDays': 14}, 'petrol': {'dailyAverage': 0.3, 'daysOfCover': 53.3, 'windowDays': 7}},
        'machines': [
          {'machineId': 'pc', 'name': 'PC210', 'ownership': 'owned', 'fuelType': 'diesel', 'meterUnit': 'hours', 'litres': 100, 'fills': 1},
          {'machineId': 'vib', 'name': 'Needle vibrator', 'ownership': 'owned', 'fuelType': 'petrol', 'meterUnit': 'hours', 'litres': 4, 'fills': 1},
        ],
        'hiredOwners': [{'ownerName': 'Wani Infra', 'fuelType': 'diesel', 'litres': 250}],
        'staff': [],
        'warnings': [
          {'kind': 'unpriced_receipts', 'fuelType': 'diesel', 'count': 1, 'litres': 600},
          {'kind': 'no_meter', 'machines': [{'machineId': 'vib', 'name': 'Needle vibrator', 'fills': 1}]},
        ],
      },
      'pump': {'supplier': {'id': 'hfs', 'name': 'Hazratbal Filling Station', 'rate': 96.42}, 'balance': 100000, 'lines': []},
    };

    test('reads petrol alone: its stock, entries, machines and warnings', () {
      final p = parseRegister(mixed, fuel: 'petrol');
      expect(p.fuel, 'petrol');
      expect(p.stockNow, 16);
      expect(p.receivedThisMonth, 20);
      expect(p.entries.map((e) => e.id), ['p2', 'p1']);
      expect(p.machineUse.map((u) => u.name), ['Needle vibrator']);
      expect(p.hiredByFirm, isEmpty);
      expect(p.warnings, hasLength(1));
      expect(p.warnings.single, contains('Needle vibrator'));
      // The pump account stays with the diesel register.
      expect(p.pump, isNull);
    });

    test('and the diesel register no longer shows petrol', () {
      final d = parseRegister(mixed);
      expect(d.entries.map((e) => e.id), ['d1']);
      expect(d.hiredByFirm, {'Wani Infra': 250});
      expect(d.warnings.single, contains('so the diesel can be costed'));
      expect(d.pump, isNotNull);
      expect(coverLevelLabel(CoverLevel.low, fuel: 'petrol'), 'Buy petrol now');
    });
  });
}

