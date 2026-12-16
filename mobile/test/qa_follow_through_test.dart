import 'dart:typed_data';

import 'package:clock/clock.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kipl_projectos/core/auth/auth_provider.dart';
import 'package:kipl_projectos/core/auth/user_model.dart';
import 'package:kipl_projectos/core/sync/sync_service.dart';
import 'package:kipl_projectos/features/qa/cube_contract.dart';
import 'package:kipl_projectos/features/qa/qa_provider.dart';
import 'package:kipl_projectos/features/qa/screens/qa_screen.dart';
import 'package:kipl_projectos/features/qa/widgets/cube_register.dart';
import 'package:kipl_projectos/shared/theme/app_theme.dart';

import 'support/platform_mocks.dart';

/// QA follow-through: the cube register, an NCR from raised to closed, and an
/// inspection opened to its answers. Writes are captured, not sent.
class _SeededQa extends QaNotifier {
  _SeededQa(super.dio, super.projectId, super.userName, super.sync, this._seed);
  final QaState _seed;
  final List<String> verified = [];
  final List<(String, String)> closed = [];
  final List<(String, String, Map<String, dynamic>)> breaks = [];
  final List<Map<String, dynamic>> raised = [];

  @override
  Future<bool> createNcr(Map<String, dynamic> payload) async {
    raised.add(Map.of(payload));
    return true;
  }

  @override
  Future<void> init() async => state = _seed;

  @override
  Future<void> fetchCubeTests() async {}

  @override
  Future<String?> verifyNcr(String ncrId) async {
    verified.add(ncrId);
    return null;
  }

  @override
  Future<bool> closeNcr(String ncrId, String correctiveAction,
      {String? rootCause, List<QaPhoto> photos = const []}) async {
    closed.add((ncrId, correctiveAction));
    return true;
  }

  @override
  Future<String?> recordCubeBreak(String cubeId, String age, Map<String, dynamic> payload) async {
    breaks.add((cubeId, age, payload));
    return null;
  }

  final List<(String, Map<String, dynamic>)> registerEntries = [];

  @override
  Future<String?> updateCubeRegister(String cubeId, Map<String, dynamic> payload) async {
    registerEntries.add((cubeId, payload));
    return null;
  }
}

/// No network: every request fails before it is delivered.
class _Offline implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<Uint8List>? body, Future<void>? cancel) async =>
      throw DioException.connectionError(requestOptions: options, reason: 'offline');

  @override
  void close({bool force = false}) {}
}

/// Queues instead of storing, and says what it queued.
class _Queue extends SyncService {
  _Queue() : super(Dio(), const FlutterSecureStorage(), 'u1');
  final List<Map<String, dynamic>> queued = [];

  @override
  Future<bool> enqueue({
    required String endpoint,
    String method = 'POST',
    required Map<String, dynamic> payload,
    String? replaceKey,
  }) async {
    queued.add({'endpoint': endpoint, ...payload});
    return true;
  }
}

/// A notifier whose state starts with photos already attached.
class _WithPhotos extends QaNotifier {
  _WithPhotos(super.dio, super.projectId, super.userName, super.sync);

  @override
  Future<void> init() async => state = const QaState(
        photoUrls: ['https://res.cloudinary.com/kipl/qa/raft-1.jpg'],
        pendingPhotos: [
          {'filename': 'qa_1.jpg', 'mime': 'image/jpeg', 'data': 'AAAA'},
        ],
      );
}

Map<String, dynamic> _cube(
  String code,
  String grade,
  String cast,
  String stage, {
  bool atRisk = false,
  List<num> loads7 = const [],
  List<num> loads28 = const [],
  String? avg7,
  String? avg28,
  String? predicted,
  String fck = '25.00',
  String where = 'Aeration Tank 1',
  String element = 'Raft slab',
  Map<String, dynamic>? acceptance,
}) {
  final c = DateTime.parse(cast);
  String d(int days) => c.add(Duration(days: days)).toIso8601String().split('T').first;
  return {
    'id': code,
    'sampleCode': code,
    'pourLocation': where,
    'structureElement': element,
    'grade': grade,
    'cementType': 'OPC_53',
    'castDate': cast,
    'fckRequiredMpa': fck,
    'test7dDate': d(7),
    'test28dDate': d(28),
    if (loads7.isNotEmpty) 'break7dDate': d(7),
    if (loads28.isNotEmpty) 'break28dDate': d(28),
    for (var i = 0; i < loads7.length; i++) 'load7d${i + 1}Kn': '${loads7[i]}.00',
    for (var i = 0; i < loads28.length; i++) 'load28d${i + 1}Kn': '${loads28[i]}.00',
    'avgStrength7dMpa': avg7,
    'avgStrength28dMpa': avg28,
    'predicted28dMpa': predicted,
    'slumpMm': '100.00',
    'waterCementRatio': '0.45',
    'stage': stage,
    'atRisk': atRisk,
    'acceptance': acceptance,
  };
}

void main() {
  setUp(installPlatformMocks);

  // A Wednesday in December, so the register has a break overdue and one due.
  final today = DateTime(2026, 12, 9, 10);

  const manager = UserModel(
    id: 'u1',
    name: 'Shahid Parvez Khan',
    email: 'shahid@kipl.com',
    role: 'project_manager',
    projectId: 'p1',
  );

  final cubes = [
    _cube('C-022', 'M25', '2026-12-08', 'CAST', where: 'Inlet chamber', element: 'Walls'),
    _cube('C-021', 'M25', '2026-11-30', '7D_DUE', where: 'Aeration Tank 2, raft bay 3'),
    _cube('C-020', 'M25', '2026-11-25', '7D_TESTED',
        atRisk: true, loads7: [345, 360, 352], avg7: '15.66', predicted: '22.40', where: 'SBR basin wall'),
    _cube('C-019', 'M30', '2026-11-11', '28D_DUE',
        loads7: [520, 540, 515], avg7: '23.44', predicted: '33.10', fck: '30.00', where: 'Clarifier launder'),
    // Under fck on its own (23.1), which the register called failed; IS 456
    // only asks it to clear 22 and waits for a group of four.
    _cube('C-017', 'M25', '2026-11-01', 'PASSED',
        loads7: [410, 425, 418], loads28: [640, 655, 636], avg7: '18.55', avg28: '28.61', where: 'Sludge sump',
        acceptance: {'status': 'pending', 'result': 28.61, 'group': 1, 'groupFilled': 2, 'groupMean': 25.84}),
    _cube('C-016', 'M25', '2026-10-20', 'FAILED',
        loads7: [330, 340, 335], loads28: [515, 530, 512], avg7: '14.89', avg28: '23.07', where: 'Outfall chamber',
        acceptance: {'status': 'pending', 'result': 23.07, 'group': 1, 'groupFilled': 2, 'groupMean': 25.84}),
  ].map(CubeTest.fromJson).toList();

  final ncrs = [
    const NcrItem(
      id: 'n1',
      ncrNo: 'NCR-0004',
      title: 'Honeycombing in RCC wall, Aeration Tank 1',
      description: 'Voids on the north face between 1.2 m and 1.8 m above the raft.',
      severity: 'major',
      status: 'open',
      date: '2026-12-05',
      raisedBy: 'Bilal Ahmad',
      location: 'Aeration Tank wall 3',
      targetDate: '2026-12-08',
    ),
    NcrItem(
      id: 'n2',
      ncrNo: 'NCR-0005',
      title: 'Cover blocks missing at the raft edge',
      description: 'Bottom cover under 40 mm along 6 m of the east edge.',
      severity: 'critical',
      status: 'under_review',
      date: '2026-12-06',
      raisedBy: 'Bilal Ahmad',
      targetDate: '2026-12-12',
      verifiedBy: 'u7',
      verifiedAt: DateTime.utc(2026, 12, 7, 6),
    ),
    NcrItem(
      id: 'n3',
      ncrNo: 'NCR-0006',
      title: 'Shuttering misaligned, launder wall',
      description: 'Out of line by 18 mm over 3 m.',
      severity: 'major',
      status: 'under_review',
      date: '2026-12-07',
      verifiedBy: 'u1',
      verifiedAt: DateTime.utc(2026, 12, 8, 6),
    ),
  ];

  const inspection = QaInspectionItem(
    id: 'i1',
    date: '2026-12-08',
    workItem: 'RCC raft, Aeration Tank 2',
    location: 'Bay 3',
    chainage: '1+250',
    inspectedBy: 'Bilal Ahmad',
    overallResult: 'conditional',
    passCount: 2,
    failCount: 1,
    naCount: 0,
    responses: [
      QaResponse(itemId: 'q1', question: 'Reinforcement as per bar bending schedule', result: 'pass'),
      QaResponse(itemId: 'q2', question: 'Cover blocks fixed at the specified spacing', result: 'fail', remarks: 'Missing along the east edge'),
      QaResponse(itemId: 'q3', question: 'Shuttering line, level and props checked', result: 'pass'),
    ],
  );

  final seed = QaState(
    labCtm: const LabCtm(name: 'Compression testing machine', capacityKn: 2000, level: 'none'),
    inspections: const [inspection],
    ncrs: ncrs,
    cubes: cubes,
    cubeStats: const CubeStats(totalSets: 6, pending7d: 1, pending28d: 1, passed: 1, failed: 1, atRisk: 1, passRate: 50),
    cubeAcceptance: acceptanceGrades({
      'acceptance': {
        'grades': [
          {
            'grade': 'M25', 'fck': 25, 'sigma': 4, 'sigmaSource': 'assumed', 'results': 2,
            'groupMinMean': 28.5, 'individualMin': 22, 'belowIndividual': 0, 'invalid': 0, 'incomplete': 0,
            'verdict': 'pending',
            'groups': [
              {'number': 1, 'sampleIds': ['C-016', 'C-017'], 'mean': 25.84, 'complete': false, 'complies': null},
            ],
          },
        ],
      },
    }),
  );

  // A grade that fails IS 456 twice over: four sets that each reached fck but
  // whose group of four misses 28.5, then one set under the 22 floor.
  final failing = QaState(
    cubes: [
      for (final (i, mpa) in [25.4, 25.6, 26.0, 25.2].indexed)
        _cube('F-${i + 1}', 'M25', '2026-10-0${i + 1}', 'PASSED',
            loads28: [(mpa * 22.5).round(), (mpa * 22.5).round(), (mpa * 22.5).round()], avg28: '$mpa',
            acceptance: {'status': 'group_fails', 'result': mpa, 'group': 1, 'groupFilled': 4, 'groupMean': 25.55}),
      _cube('F-5', 'M25', '2026-10-05', 'FAILED',
          loads28: [473, 473, 472], avg28: '21.01', where: 'Outfall chamber',
          acceptance: {'status': 'below_individual', 'result': 21.01, 'group': 2, 'groupFilled': 1, 'groupMean': 21.01}),
    ].map(CubeTest.fromJson).toList(),
    cubeAcceptance: acceptanceGrades({
      'acceptance': {
        'grades': [
          {
            'grade': 'M25', 'fck': 25, 'sigma': 4, 'sigmaSource': 'assumed', 'results': 5,
            'groupMinMean': 28.5, 'individualMin': 22, 'belowIndividual': 1, 'invalid': 0, 'incomplete': 0,
            'verdict': 'fails',
            'groups': [
              {'number': 1, 'sampleIds': ['F-1', 'F-2', 'F-3', 'F-4'], 'mean': 25.55, 'complete': true, 'complies': false},
              {'number': 2, 'sampleIds': ['F-5'], 'mean': 21.01, 'complete': false, 'complies': null},
            ],
          },
        ],
      },
    }),
  );

  late _SeededQa notifier;

  Widget app([QaState? state]) => ProviderScope(
        overrides: [
          currentUserProvider.overrideWith((ref) => manager),
          qaProvider.overrideWith((ref) => notifier =
              _SeededQa(Dio(), 'p1', 'Shahid', ref.watch(syncServiceProvider.notifier), state ?? seed)),
        ],
        child: MaterialApp(theme: AppTheme.dark, debugShowCheckedModeBanner: false, home: const QaScreen()),
      );

  Future<void> open(WidgetTester t, {String? tab, QaState? state}) async {
    t.view.physicalSize = const Size(390, 844);
    t.view.devicePixelRatio = 1.0;
    addTearDown(t.view.reset);
    await t.pumpWidget(app(state));
    await t.pump(const Duration(milliseconds: 400));
    if (tab != null) {
      await t.ensureVisible(find.textContaining(tab).first);
      await t.pumpAndSettle();
      await t.tap(find.textContaining(tab).first);
      await t.pumpAndSettle();
    }
  }

  /// The cube register's own list, to scroll it rather than drag a row.
  Finder cubeList() => find.descendant(of: find.byType(CubeRegister), matching: find.byType(Scrollable)).first;

  /// Opens a set's sheet: the panel's dials put the list below the fold, so
  /// the row is scrolled to first.
  Future<void> openCube(WidgetTester t, String title) async {
    await t.scrollUntilVisible(find.text(title), 200, scrollable: cubeList());
    await t.pumpAndSettle();
    await t.tap(find.text(title));
    await t.pumpAndSettle();
  }

  /// Scrolls the open sheet until [f] is built and wholly on screen. Partly
  /// is not enough: a button whose centre is below the screen's edge takes no tap.
  Future<void> reveal(WidgetTester t, Finder f) async {
    await t.scrollUntilVisible(f, 200,
        scrollable: find.descendant(of: find.byType(BottomSheet), matching: find.byType(Scrollable)).first);
    await t.ensureVisible(f);
    await t.pumpAndSettle();
  }

  Future<void> snap(WidgetTester t, String name) =>
      expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/$name.png'));

  testWidgets('cubes — the register, breaks due first', (t) async {
    await withClock(Clock.fixed(today), () async {
      await open(t, tab: 'Cubes');
      expect(find.text('2 breaks due'), findsOneWidget);
      // A dial per grade the project pours, and the CTM's calibration.
      expect(find.text('M25 · ≥ 28.5'), findsOneWidget);
      expect(find.text('M30 · ≥ 34'), findsOneWidget);
      expect(find.text('CTM: No calibration recorded'), findsOneWidget);
      await snap(t, 'qa_cubes');

      // The whole list on a tall screen, to read its order.
      t.view.physicalSize = const Size(390, 2400);
      await t.pumpAndSettle();
      expect(find.text('7-day break overdue 2 d'), findsOneWidget);
      expect(find.text('28-day break due'), findsOneWidget);
      // The two due sets lead the list, the overdue one first.
      final overdue = t.getTopLeft(find.text('C-021 · M25')).dy;
      final dueToday = t.getTopLeft(find.text('C-019 · M30')).dy;
      expect(overdue, lessThan(dueToday));
      // Cast yesterday, so it is curing: it sits below the work, not on top.
      expect(t.getTopLeft(find.text('C-022 · M25')).dy, greaterThan(dueToday));
    });
  });

  testWidgets('cubes — a break, its strengths as typed, and an outlier', (t) async {
    await withClock(Clock.fixed(today), () async {
      await open(t, tab: 'Cubes');
      await openCube(t, 'C-021 · M25');
      expect(find.text('Record the 7-day break'), findsOneWidget);

      await t.enterText(find.byKey(const ValueKey('load0')), '27');
      await t.pump();
      await reveal(t, find.byKey(const ValueKey('saveBreak')));
      await t.tap(find.byKey(const ValueKey('saveBreak')));
      await t.pumpAndSettle();
      // A strength typed where the load goes.
      expect(notifier.breaks, isEmpty);
      await reveal(t, find.text('That reads like MPa; enter the load in kN'));

      await t.enterText(find.byKey(const ValueKey('load0')), '585');
      await t.enterText(find.byKey(const ValueKey('load1')), '600');
      await t.enterText(find.byKey(const ValueKey('load2')), '450');
      // The old error fades out rather than vanishing in one frame.
      await t.pumpAndSettle();
      // The corrected load drops its error and shows its strength.
      expect(find.text('That reads like MPa; enter the load in kN'), findsNothing);
      expect(find.text('= 26.0 MPa'), findsOneWidget);
      expect(find.text('= 20.0 MPa'), findsOneWidget);
      // Each cube weighed beside its load, as the register has it: grams or kg.
      await t.enterText(find.byKey(const ValueKey('weight0')), '8240');
      await t.enterText(find.byKey(const ValueKey('weight1')), '8.19');
      await t.pumpAndSettle();
      expect(find.text('= 2.441 g/cm³'), findsOneWidget);
      expect(find.text('= 2.427 g/cm³'), findsOneWidget);
      await reveal(t, find.textContaining('more than 15% off the mean of the three'));
      await snap(t, 'qa_cube_break');
      await reveal(t, find.byKey(const ValueKey('signKipl')));
      await t.tap(find.byKey(const ValueKey('signKipl')));
      await t.pumpAndSettle();

      await reveal(t, find.byKey(const ValueKey('saveBreak')));
      await t.tap(find.byKey(const ValueKey('saveBreak')));
      await t.pumpAndSettle();
      expect(notifier.breaks, hasLength(1));
      final (id, age, payload) = notifier.breaks.single;
      expect(id, 'C-021');
      expect(age, '7d');
      expect(payload['loads7dKn'], [585, 600, 450]);
      // Cube 3 was not weighed: its place is kept, so no weight slides onto another cube.
      expect(payload['weights7dG'], [8240, 8190, null]);
      expect(payload['signedKipl'], isTrue);
      expect(payload['signedUeed'], isFalse);
      expect(payload['breakDate'], '2026-12-09');
      expect(payload.containsKey('loads28dKn'), isFalse);
    });
  });

  testWidgets('NCR — a major one is verified before anyone can close it', (t) async {
    await withClock(Clock.fixed(today), () async {
      await open(t, tab: 'NCRs');
      expect(find.text('Verify'), findsOneWidget);
      await t.tap(find.text('Honeycombing in RCC wall, Aeration Tank 1'));
      await t.pumpAndSettle();
      expect(find.byKey(const ValueKey('verifyNcr')), findsOneWidget);
      expect(find.byKey(const ValueKey('closeNcr')), findsNothing);
      expect(find.text('Target 08/12/2026, overdue'), findsOneWidget);
      await t.tap(find.byKey(const ValueKey('verifyNcr')));
      await t.pumpAndSettle();
      expect(notifier.verified, ['n1']);
    });
  });

  testWidgets('NCR — verified by someone else, closed here with the correction', (t) async {
    await withClock(Clock.fixed(today), () async {
      await open(t, tab: 'NCRs');
      // Verified is still open: it used to read as closed.
      expect(find.text('Verified'), findsWidgets);
      await t.tap(find.text('Cover blocks missing at the raft edge'));
      await t.pumpAndSettle();
      expect(find.text('Verified, awaiting correction'), findsOneWidget);
      await snap(t, 'qa_ncr_detail');

      await reveal(t, find.byKey(const ValueKey('closeNcr')));
      await t.tap(find.byKey(const ValueKey('closeNcr')));
      await t.pumpAndSettle();
      await reveal(t, find.text('Record what was done to correct it'));
      expect(notifier.closed, isEmpty);

      await reveal(t, find.byKey(const ValueKey('correctiveAction')));
      await t.enterText(find.byKey(const ValueKey('correctiveAction')),
          'Cover blocks fixed at 50 mm and checked before the pour');
      await reveal(t, find.byKey(const ValueKey('closeNcr')));
      await t.tap(find.byKey(const ValueKey('closeNcr')));
      await t.pumpAndSettle();
      expect(notifier.closed, [('n2', 'Cover blocks fixed at 50 mm and checked before the pour')]);
    });
  });

  testWidgets('NCR — whoever verified it is not offered the close', (t) async {
    await withClock(Clock.fixed(today), () async {
      await open(t, tab: 'NCRs');
      await t.dragUntilVisible(find.text('Shuttering misaligned, launder wall'),
          find.text('Cover blocks missing at the raft edge'), const Offset(0, -300));
      await t.pumpAndSettle();
      await t.tap(find.text('Shuttering misaligned, launder wall'));
      await t.pumpAndSettle();
      expect(find.textContaining('You verified this NCR'), findsOneWidget);
      expect(find.byKey(const ValueKey('closeNcr')), findsNothing);
    });
  });

  testWidgets('inspection — opens to its answers, failures first', (t) async {
    await withClock(Clock.fixed(today), () async {
      await open(t);
      await t.tap(find.text('RCC raft, Aeration Tank 2'));
      await t.pumpAndSettle();
      final failed = t.getTopLeft(find.text('Cover blocks fixed at the specified spacing')).dy;
      final passed = t.getTopLeft(find.text('Reinforcement as per bar bending schedule')).dy;
      expect(failed, lessThan(passed));
      expect(find.text('Missing along the east edge'), findsOneWidget);
      expect(find.textContaining('no NCR was raised'), findsOneWidget);
    });
  });

  testWidgets('cubes — two loads are not a set', (t) async {
    await withClock(Clock.fixed(today), () async {
      await open(t, tab: 'Cubes');
      await openCube(t, 'C-021 · M25');
      await t.enterText(find.byKey(const ValueKey('load0')), '585');
      await t.enterText(find.byKey(const ValueKey('load1')), '600');
      await t.pumpAndSettle();
      await reveal(t, find.byKey(const ValueKey('saveBreak')));
      await t.tap(find.byKey(const ValueKey('saveBreak')));
      await t.pumpAndSettle();
      await reveal(t, find.textContaining('Enter all three crushing loads'));
      expect(notifier.breaks, isEmpty);
    });
  });

  testWidgets('NCR — each raise carries its own request key', (t) async {
    await withClock(Clock.fixed(today), () async {
      await open(t, tab: 'NCRs');
      Future<void> raiseOne(String what) async {
        await t.tap(find.text('Raise NCR'));
        await t.pumpAndSettle();
        await t.enterText(find.byType(TextFormField).at(0), what);
        await t.enterText(find.byType(TextFormField).at(1), 'Seen on the morning walk-round');
        await reveal(t, find.widgetWithText(FilledButton, 'Raise NCR'));
        await t.tap(find.widgetWithText(FilledButton, 'Raise NCR'));
        await t.pumpAndSettle();
      }

      await raiseOne('Honeycombing at the launder');
      await raiseOne('Cold joint in the sump wall');
      expect(notifier.raised, hasLength(2));
      final keys = notifier.raised.map((p) => p['requestKey'] as String).toList();
      expect(keys.every((k) => RegExp(r'^ncr-[0-9]+-[0-9a-f]+$').hasMatch(k)), isTrue);
      // A new NCR, a new key: the second must not be answered with the first.
      expect(keys[0], isNot(keys[1]));
    });
  });

  test('an inspection queued offline takes its photos with it, not into the next one', () async {
    installPlatformMocks();
    final dio = Dio()..httpClientAdapter = _Offline();
    final queue = _Queue();
    final qa = _WithPhotos(dio, 'p1', 'Bilal Ahmad', queue);
    await Future<void>.delayed(Duration.zero);

    final ok = await qa.submitInspection({'workItem': 'RCC raft', 'responses': <Map<String, dynamic>>[]});

    expect(ok, isTrue);
    expect(queue.queued.single['photos'], ['https://res.cloudinary.com/kipl/qa/raft-1.jpg']);
    expect((queue.queued.single['pendingPhotos'] as List), hasLength(1));
    expect(qa.state.photoUrls, isEmpty);
    expect(qa.state.pendingPhotos, isEmpty);
  });

  // S.No 24 of the site's handwritten register, as the server sends it.
  final book = QaState(
    cubes: [
      CubeTest.fromJson({
        'id': 's24', 'registerNo': 24, 'sampleCode': 'REG-024', 'grade': 'M30', 'fckRequiredMpa': '30.00',
        'pourLocation': 'Blower Room P-01, P-02', 'structureElement': 'Pile', 'castDate': '2026-09-15',
        'test7dDate': '2026-09-22', 'break7dDate': '2026-09-22', 'test28dDate': '2026-10-13', 'break28dDate': '2026-10-13',
        'load7d1Kn': '510.00', 'load7d2Kn': '530.00', 'load7d3Kn': '500.00',
        'weight7d1G': '8240.0', 'weight7d2G': '8192.0', 'weight7d3G': '8224.0',
        'load28d1Kn': '790.00', 'load28d2Kn': '810.00', 'load28d3Kn': '760.00',
        'weight28d1G': '8321.0', 'weight28d2G': '8290.0', 'weight28d3G': '8271.0',
        'avgStrength7dMpa': '22.82', 'avgStrength28dMpa': '34.96', 'predicted28dMpa': '30.69',
        'stage': 'PASSED', 'atRisk': false,
        'signedKipl7d': true, 'signedUeed7d': false, 'signedKipl28d': true, 'signedUeed28d': false,
      }),
    ],
  );

  testWidgets('cubes — a register line: weights, densities, and UEED yet to sign', (t) async {
    await withClock(Clock.fixed(today), () async {
      await open(t, tab: 'Cubes', state: book);
      await openCube(t, 'S.No 24 · REG-024 · M30');
      expect(find.text('Cube 1: 8240 g, 2.441 g/cm³'), findsOneWidget);
      expect(find.text('Cube 3: 8271 g, 2.451 g/cm³'), findsOneWidget);
      expect(find.text('KIPL signed'), findsNWidgets(2));
      expect(find.text('UEED not signed'), findsNWidgets(2));
      await reveal(t, find.byKey(const ValueKey('sign-28d-UEED')));
      await snap(t, 'qa_cube_register_line');

      // UEED's countersignature goes in as a register entry, not a re-break.
      await t.tap(find.byKey(const ValueKey('sign-28d-UEED')));
      await t.pumpAndSettle();
      final (id, entry) = notifier.registerEntries.single;
      expect(id, 's24');
      expect(entry, {'signedUeed28d': true});
      expect(notifier.breaks, isEmpty);
    });
  });

  testWidgets('cubes — IS 456 judges groups of four, not each set against fck', (t) async {
    await withClock(Clock.fixed(today), () async {
      await open(t, tab: 'Cubes', state: failing);
      expect(find.text('2 fail IS 456'), findsOneWidget);
      expect(find.textContaining('0 of 1 group of four meet'), findsOneWidget);
      expect(find.text('Does not comply'), findsOneWidget);
      expect(find.text('Group 1 (F-1, F-2, F-3, F-4): 25.55 MPa, misses 28.5'), findsOneWidget);
      expect(find.text('1 result under 22 MPa'), findsOneWidget);
      expect(find.textContaining('IS 456 16.4'), findsOneWidget);
      await snap(t, 'qa_cubes_is456');

      // Every one of F-1 to F-4 reached 25, and their group still fails: on
      // the rows, below the panel, read on a tall screen.
      t.view.physicalSize = const Size(390, 2400);
      await t.pumpAndSettle();
      expect(find.text('Group 1 fails'), findsNWidgets(4));
      t.view.physicalSize = const Size(390, 844);
      await t.pumpAndSettle();

      await t.scrollUntilVisible(find.text('F-5 · M25'), 200, scrollable: cubeList());
      await t.pumpAndSettle();
      expect(find.text('Below 22 MPa'), findsOneWidget);
      await t.tap(find.text('F-5 · M25'));
      await t.pumpAndSettle();
      expect(find.textContaining('21.01 MPa is under the 22 MPa IS 456 allows for any single M25 result'), findsOneWidget);
    });
  });

  testWidgets('cubes — a set under fck that clears 22 waits for its group', (t) async {
    await withClock(Clock.fixed(today), () async {
      await open(t, tab: 'Cubes');
      await t.scrollUntilVisible(find.text('C-016 · M25'), 200, scrollable: cubeList());
      await t.pumpAndSettle();
      // Not "Failed", as the register used to say of 23.1 against 25.
      expect(find.text('Group 1: 2 of 4'), findsNWidgets(2));
      expect(find.text('Failed'), findsNothing);
      await t.tap(find.text('C-016 · M25'));
      await t.pumpAndSettle();
      expect(
        find.text('Group 1 has 2 of its 4 results, 25.84 MPa so far against 28.5 needed. '
            'This result clears the 22 MPa minimum for any single M25 result.'),
        findsOneWidget,
      );
    });
  });

  testWidgets('cubes — the grade card names the groups it leaves out, and says "so far"', (t) async {
    GroupAcceptance group(int n, bool? ok) => GroupAcceptance(
        number: n, sampleIds: ['g$n-a', 'g$n-b', 'g$n-c', 'g$n-d'], mean: ok == false ? 27.1 : 29.4, complete: ok != null, complies: ok);
    Future<void> card(List<GroupAcceptance> groups, String verdict) async {
      await t.pumpWidget(MaterialApp(
        theme: AppTheme.dark,
        home: Scaffold(
          body: GradeAcceptanceCard(
            cubes: const [],
            grade: GradeAcceptance(
              grade: 'M25', fck: 25, sigma: 4, sigmaEstablished: false, results: groups.length * 4,
              groupMinMean: 28.5, individualMin: 22, groups: groups, verdict: verdict,
            ),
          ),
        ),
      ));
    }

    // 1 met, 2 failed, 3 and 4 met, 5 filling: 2 is shown, so the summary
    // is "1 and 3", not "1 to 2".
    await card([group(1, true), group(2, false), group(3, true), group(4, true), group(5, null)], 'fails');
    expect(find.text('Groups 1 and 3 met the mean.'), findsOneWidget);
    expect(find.textContaining('Group 2 ('), findsOneWidget);

    await card([group(1, true), group(2, true), group(3, null)], 'complies');
    expect(find.text('Complies so far'), findsOneWidget);
    await card([group(1, true), group(2, true)], 'complies');
    expect(find.text('Complies'), findsOneWidget);
  });
}
