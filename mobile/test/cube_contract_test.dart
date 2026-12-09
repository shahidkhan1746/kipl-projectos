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
}
