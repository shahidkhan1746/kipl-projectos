import 'package:flutter_test/flutter_test.dart';
import 'package:kipl_projectos/features/qa/cube_contract.dart';
import 'package:kipl_projectos/features/qa/widgets/cube_register.dart';

/// The app's half of the cube contract, against the figures the website's
/// cubeContract.ts produces for the same inputs.
void main() {
  test('strength from load on the 150 mm cube', () {
    expect(strengthMpa(562.5), 25.0);
    expect(strengthMpa(585), 26.0);
    expect(strengthMpa(600), 26.67);
  });

  test('an outlier is more than 15% off the mean of three', () {
    expect(hasOutlier([26.0, 26.67, 20.0]), isTrue);
    expect(hasOutlier([26.0, 26.67, 23.0]), isFalse);
    // Two cubes are not a set to judge.
    expect(hasOutlier([26.0, 10.0]), isFalse);
    expect(hasOutlier([0, 0, 0]), isFalse);
  });

  test('loads keep what was typed, without blanks or zeros', () {
    expect(breakLoads(['585', ' 600 ', '', '0', 'abc', '1,020']), [585, 600, 1020]);
  });

  test('a row reads its decimal strings and its stage', () {
    final c = CubeTest.fromJson({
      'id': 'x',
      'sampleCode': 'C-001',
      'grade': 'M30',
      'castDate': '2026-11-11',
      'fckRequiredMpa': '30.00',
      'test7dDate': '2026-11-18',
      'test28dDate': '2026-12-09',
      'load7d1Kn': '520.00',
      'load7d2Kn': null,
      'load7d3Kn': '515.00',
      'avgStrength7dMpa': '23.44',
      'stage': '28D_DUE',
      'atRisk': false,
    });
    expect(c.fckMpa, 30);
    expect(c.loads7d, [520, 515]);
    expect(c.avg7dMpa, 23.44);
    expect(c.stage, CubeStage.twentyEightDue);
    expect(c.breakDue, '28d');
    expect(c.overdueDays(DateTime(2026, 12, 9, 18)), 0);
    expect(c.overdueDays(DateTime(2026, 12, 12)), 3);
  });

  test('an unknown stage reads as cast, never as a result', () {
    expect(cubeStageFrom('SOMETHING_NEW'), CubeStage.cast);
    expect(cubeStageFrom(null), CubeStage.cast);
  });

  test('the create payload sends no target strength and drops blanks', () {
    final p = cubeCreatePayload(
      projectId: 'p1',
      sampleCode: ' C-014 ',
      pourLocation: 'Aeration Tank 1',
      structureElement: '',
      grade: 'M25',
      cementType: 'OPC_53',
      castDate: '2026-12-09',
      curingMethod: 'Water Curing',
      waterCementRatio: '0.45',
      slumpMm: '',
      cementBrand: '  ',
    );
    expect(p['sampleCode'], 'C-014');
    expect(p['waterCementRatio'], 0.45);
    expect(p.containsKey('fckRequiredMpa'), isFalse);
    expect(p.containsKey('slumpMm'), isFalse);
    expect(p.containsKey('cementBrand'), isFalse);
    expect(p['cubeCount'], 6);
  });

  test('the break payload names its loads by age', () {
    final seven = cubeBreakPayload(age: '7d', loadsKn: [585, 600], breakDate: '2026-12-09', remarks: ' ');
    expect(seven['loads7dKn'], [585, 600]);
    expect(seven.containsKey('loads28dKn'), isFalse);
    expect(seven.containsKey('remarks'), isFalse);
    final twentyEight = cubeBreakPayload(age: '28d', loadsKn: [640], breakDate: '2026-12-09', technicianName: 'Lab');
    expect(twentyEight['loads28dKn'], [640]);
    expect(twentyEight['technicianName'], 'Lab');
  });

  test('work order: due breaks first, most overdue first, then at risk', () {
    CubeTest cube(String id, String stage, String due, {bool risk = false}) => CubeTest.fromJson({
          'id': id,
          'castDate': '2026-11-01',
          'test7dDate': due,
          'test28dDate': due,
          'stage': stage,
          'atRisk': risk,
        });
    final today = DateTime(2026, 12, 9);
    final order = cubeWorkOrder([
      cube('passed', 'PASSED', '2026-11-29'),
      cube('risk', '7D_TESTED', '2026-12-20', risk: true),
      cube('dueToday', '28D_DUE', '2026-12-09'),
      cube('late', '7D_DUE', '2026-12-05'),
    ], today);
    expect(order.map((c) => c.id), ['late', 'dueToday', 'risk', 'passed']);
  });

  test('a row carries its IS 456 verdict, and an unknown one is no verdict', () {
    CubeTest row(Object? acceptance) => CubeTest.fromJson({'id': 'x', 'castDate': '2026-10-01', 'stage': 'PASSED', 'acceptance': acceptance});
    final a = row({'status': 'below_individual', 'result': 21.01, 'group': 2, 'groupFilled': 1, 'groupMean': 21.01}).acceptance!;
    expect(a.status, AcceptanceStatus.belowIndividual);
    expect(a.result, 21.01);
    expect(a.failing, isTrue);
    expect(row({'status': 'something_new'}).acceptance, isNull);
    expect(row(null).acceptance, isNull);
  });

  test('grades read off the list response, with their failures counted', () {
    final grades = acceptanceGrades({
      'items': [],
      'acceptance': {
        'grades': [
          {
            'grade': 'M30', 'fck': '30', 'sigma': 5, 'sigmaSource': 'established', 'results': 31,
            'groupMinMean': 34, 'individualMin': 27, 'belowIndividual': 2, 'verdict': 'fails',
            'groups': [
              {'number': 1, 'sampleIds': ['a', 'b', 'c', 'd'], 'mean': '33.1', 'complete': true, 'complies': false},
              {'number': 2, 'sampleIds': ['e'], 'mean': 35, 'complete': false, 'complies': null},
            ],
          },
        ],
      },
    });
    final g = grades.single;
    expect(g.sigmaEstablished, isTrue);
    expect(g.groups.first.mean, 33.1);
    expect(g.groups.last.complies, isNull);
    expect(g.failures, 3);
    expect(acceptanceGrades({'items': [], 'stats': {}}), isEmpty);
  });

  test('group numbers read as runs, in words', () {
    expect(numberRuns([1, 3]), '1 and 3');
    expect(numberRuns([1, 2, 3, 5]), '1 to 3 and 5');
    expect(numberRuns([1, 2, 4, 5]), '1, 2, 4 and 5');
    expect(numberRuns([1, 2, 3, 5, 7, 8]), '1 to 3, 5, 7 and 8');
  });

  // ── The handwritten register: S.No 24, Blower Room P-01, P-02, M30 ───────
  group('register', () {
    test('weights in grams as the book writes them, or kg', () {
      expect(parseWeight('8240').grams, 8240);
      expect(parseWeight('8.24').grams, 8240);
      expect(parseWeight('').grams, isNull);
      expect(parseWeight('').error, isNull);
      expect(parseWeight('824').error, '824 g is not a 150 mm cube');
      expect(parseWeight('abc').error, isNotNull);
    });

    test('density is weight over 3375 cm³, to three places', () {
      expect([8240.0, 8192.0, 8224.0].map(cubeDensityGcc).toList(), [2.441, 2.427, 2.437]);
    });

    test('a row reads its S.No, lines and signatures, or works the lines out itself', () {
      final c = CubeTest.fromJson({
        'id': 's24', 'sampleCode': 'REG-024', 'grade': 'M30', 'pourLocation': 'Blower Room P-01, P-02',
        'structureElement': 'Pile', 'castDate': '2026-09-15', 'fckRequiredMpa': '30.00', 'stage': 'PASSED',
        'registerNo': 24,
        'load7d1Kn': '510.00', 'load7d2Kn': '530.00', 'load7d3Kn': '500.00',
        'weight7d1G': '8240.0', 'weight7d2G': '8192.0', 'weight7d3G': '8224.0',
        'load28d1Kn': '790.00', 'load28d2Kn': '810.00', 'load28d3Kn': '760.00',
        'signedKipl7d': true, 'signedUeed7d': false, 'signedKipl28d': true, 'signedUeed28d': false,
      });
      expect(c.title, 'S.No 24 · REG-024 · M30');
      expect(c.lines7d.map((l) => l.densityGcc), [2.441, 2.427, 2.437]);
      expect(c.lines7d.map((l) => l.strengthNmm2), [22.67, 23.56, 22.22]);
      expect(c.lines28d[1].weightG, isNull);
      expect(c.lines28d[1].strengthNmm2, 36.0);
      expect(c.signedKipl28d, isTrue);
      expect(c.signedUeed28d, isFalse);

      final sent = CubeTest.fromJson({
        'id': 'x', 'sampleCode': 'X', 'grade': 'M30', 'castDate': '2026-09-15', 'stage': 'CAST',
        'register': {
          'cubes7d': [for (var n = 1; n <= 3; n++) {'n': n, 'weightG': 8000, 'densityGcc': 2.37, 'loadKn': 500, 'strengthNmm2': 22.22}],
          'cubes28d': [],
        },
      });
      expect(sent.lines7d.first.densityGcc, 2.37);
      expect(sent.lines28d, hasLength(3));
      expect(sent.title, 'X · M30');
    });

    test('an S.No goes with a new set, and names it when no number is typed', () {
      final p = cubeCreatePayload(
        projectId: 'p', sampleCode: ' ', pourLocation: 'SBR raft', structureElement: '', grade: 'M30',
        cementType: 'OPC_53', castDate: '2026-12-08', curingMethod: 'Water Curing', registerNo: '28');
      expect(p['sampleCode'], 'REG-028');
      expect(p['registerNo'], 28);
      final q = cubeCreatePayload(
        projectId: 'p', sampleCode: 'C-1', pourLocation: 'x', structureElement: '', grade: 'M30',
        cementType: 'OPC_53', castDate: '2026-12-08', curingMethod: 'Water Curing');
      expect(q.containsKey('registerNo'), isFalse);
    });

    test('a break carries its weights and signatures, and no weights when none were weighed', () {
      final p = cubeBreakPayload(age: '7d', loadsKn: [510, 530, 500], breakDate: '2026-09-22',
          weightsG: [8240, 8192, 8224], signedKipl: true, signedUeed: false);
      expect(p['weights7dG'], [8240, 8192, 8224]);
      expect(p['signedKipl'], isTrue);
      expect(p['signedUeed'], isFalse);
      final q = cubeBreakPayload(age: '28d', loadsKn: [790, 810, 760], breakDate: '2026-10-13', weightsG: [null, null, null]);
      expect(q.containsKey('weights28dG'), isFalse);
      expect(q.containsKey('signedKipl'), isFalse);
    });
  });

  group('dials and the CTM', () {
    test('a grade with no results is judged by the Table 8 limits', () {
      final m25 = StrengthMeter.of('M25', null);
      expect([m25.fck, m25.groupMin, m25.individualMin, m25.mean, m25.level], [25, 28.5, 22, null, 'unknown']);
      expect(StrengthMeter.of('M30', null).groupMin, 34);
      expect([m25.min, m25.max], [15, 40]);
    });

    test('the latest group is read against the server\'s limits', () {
      final m30 = GradeAcceptance.fromJson({
        'grade': 'M30', 'fck': 30, 'sigma': 5, 'sigmaSource': 'assumed', 'results': 4, 'groupMinMean': 34, 'individualMin': 27, 'verdict': 'complies',
        'groups': [{'number': 1, 'sampleIds': ['a', 'b', 'c', 'd'], 'mean': 35.03, 'complete': true, 'complies': true}],
      });
      final m = StrengthMeter.of('M30', m30);
      expect([m.mean, m.filled, m.group, m.level], [35.03, 4, 1, 'good']);
      expect(m.at(m.min), 0);
      expect(m.at(m.max), 1);
    });

    test('the site CTM and each break\'s calibration', () {
      final ctm = LabCtm.site([
        {'kind': 'ctm', 'active': false, 'name': 'Old'},
        {'kind': 'ctm', 'active': true, 'name': 'Compression testing machine', 'capacityKn': '2000.0', 'calibrations': [{}],
          'now': {'status': 'valid', 'level': 'ok', 'daysLeft': 302, 'calibration': {'validUntil': '2027-10-14'}}},
      ])!;
      expect(ctm.statusText, 'In calibration to 14/10/2027');
      expect(ctm.capacityKn, 2000);
      expect(LabCtm.site([]), isNull);
      final c = CubeTest.fromJson({
        'id': 'x', 'sampleCode': 'X', 'grade': 'M30', 'castDate': '2026-09-15', 'stage': 'PASSED',
        'ctm': {'break7d': {'status': 'before_first'}, 'break28d': {'status': 'valid'}},
      });
      expect(calibrationProblem(c.ctm7d), 'Before the CTM\'s first calibration');
      expect(calibrationProblem(c.ctm28d), isNull);
      expect(cubeGrades, ['M25', 'M30']);
    });
  });
}
