import '../../core/utils/json_parsers.dart';

/// The concrete cube register, as GET /qa/cube-tests sends it.
///
/// Mirrors frontend/src/pages/qa/cubeContract.ts so the website and the app
/// read a row the same way and send the same payloads. The server derives the
/// stage (backend/src/qa/cube-status.ts); the app never reconstructs it.

/// Crushing area of the standard 150 x 150 mm cube, in mm².
const cubeAreaMm2 = 22500;

/// The grades the server knows the target strength of. Any other grade is
/// judged against M25's, so the form offers only these.
const cubeGrades = ['M15', 'M20', 'M25', 'M30', 'M35', 'M40', 'M50'];

/// Cement types, in the words the server stores, with how a site says them.
const cubeCementTypes = {
  'OPC_53': 'OPC 53',
  'OPC_43': 'OPC 43',
  'PPC': 'PPC',
  'PSC': 'PSC',
};

/// Curing methods, as the website stores them.
const cubeCuringMethods = ['Water Curing', 'Site Curing', 'Steam Curing', 'Membrane Curing'];

enum CubeStage { cast, sevenDue, sevenTested, twentyEightDue, passed, failed }

CubeStage cubeStageFrom(String? raw) => switch (raw) {
      '7D_DUE' => CubeStage.sevenDue,
      '7D_TESTED' => CubeStage.sevenTested,
      '28D_DUE' => CubeStage.twentyEightDue,
      'PASSED' => CubeStage.passed,
      'FAILED' => CubeStage.failed,
      _ => CubeStage.cast,
    };

/// Strength in MPa from a crushing load in kN, on the 150 mm cube.
double strengthMpa(double loadKn) => double.parse((loadKn * 1000 / cubeAreaMm2).toStringAsFixed(2));

double? _mean(List<double> values) => values.isEmpty ? null : values.reduce((a, b) => a + b) / values.length;

/// IS 456: a specimen more than 15% from the set's mean is an outlier and the
/// set should not be accepted on it. Only judged on a full set of three, and
/// never against a zero mean.
bool hasOutlier(List<double> strengths) {
  if (strengths.length < 3) return false;
  final mean = _mean(strengths)!;
  if (mean <= 0) return false;
  return strengths.any((s) => (s - mean).abs() / mean > 0.15);
}

/// The loads the operator actually entered: blanks and zeros dropped.
List<double> breakLoads(List<String> typed) => typed
    .map((t) => double.tryParse(t.trim().replaceAll(',', '')))
    .whereType<double>()
    .where((v) => v > 0)
    .toList();

class CubeTest {
  const CubeTest({
    required this.id,
    required this.sampleCode,
    required this.pourLocation,
    required this.structureElement,
    required this.grade,
    required this.castDate,
    required this.fckMpa,
    required this.stage,
    required this.atRisk,
    this.cementType,
    this.test7dDate,
    this.test28dDate,
    this.break7dDate,
    this.break28dDate,
    this.loads7d = const [],
    this.loads28d = const [],
    this.avg7dMpa,
    this.avg28dMpa,
    this.predicted28dMpa,
    this.slumpMm,
    this.waterCementRatio,
    this.technicianName,
    this.remarks,
  });

  final String id;
  final String sampleCode;
  final String pourLocation;
  final String structureElement;
  final String grade;
  final String? cementType;
  final DateTime castDate;

  /// The characteristic strength this grade has to reach at 28 days.
  final double fckMpa;
  final CubeStage stage;

  /// The 7-day break projected 28 days below fck, and no 28-day result yet.
  final bool atRisk;

  /// When each break is due: cast + 7 and cast + 28.
  final DateTime? test7dDate;
  final DateTime? test28dDate;

  /// When each was actually crushed.
  final DateTime? break7dDate;
  final DateTime? break28dDate;
  final List<double> loads7d;
  final List<double> loads28d;
  final double? avg7dMpa;
  final double? avg28dMpa;
  final double? predicted28dMpa;
  final double? slumpMm;
  final double? waterCementRatio;
  final String? technicianName;
  final String? remarks;

  static DateTime? _date(Object? v) => v is String && v.isNotEmpty ? DateTime.tryParse(v) : null;

  static List<double> _loads(Map<String, dynamic> j, String age) => [
        for (final k in ['load${age}1Kn', 'load${age}2Kn', 'load${age}3Kn'])
          if (jsonDouble(j[k]) != null) jsonDouble(j[k])!,
      ];

  factory CubeTest.fromJson(Map<String, dynamic> j) => CubeTest(
        id: j['id'] as String? ?? '',
        sampleCode: j['sampleCode'] as String? ?? '',
        pourLocation: j['pourLocation'] as String? ?? '',
        structureElement: j['structureElement'] as String? ?? '',
        grade: j['grade'] as String? ?? '',
        cementType: j['cementType'] as String?,
        castDate: _date(j['castDate']) ?? DateTime(2000),
        // Decimal columns arrive as strings.
        fckMpa: jsonDouble(j['fckRequiredMpa']) ?? 25,
        stage: cubeStageFrom(j['stage'] as String?),
        atRisk: j['atRisk'] == true,
        test7dDate: _date(j['test7dDate']),
        test28dDate: _date(j['test28dDate']),
        break7dDate: _date(j['break7dDate']),
        break28dDate: _date(j['break28dDate']),
        loads7d: _loads(j, '7d'),
        loads28d: _loads(j, '28d'),
        avg7dMpa: jsonDouble(j['avgStrength7dMpa']),
        avg28dMpa: jsonDouble(j['avgStrength28dMpa']),
        predicted28dMpa: jsonDouble(j['predicted28dMpa']),
        slumpMm: jsonDouble(j['slumpMm']),
        waterCementRatio: jsonDouble(j['waterCementRatio']),
        technicianName: j['technicianName'] as String?,
        remarks: j['remarks'] as String?,
      );

  /// The break someone has to do next, if any: '7d' or '28d'.
  String? get breakDue => switch (stage) {
        CubeStage.sevenDue => '7d',
        CubeStage.twentyEightDue => '28d',
        _ => null,
      };

  /// The date the next break falls on, whether or not it is due yet.
  DateTime? get nextBreakDate => switch (stage) {
        CubeStage.cast || CubeStage.sevenDue => test7dDate,
        CubeStage.sevenTested || CubeStage.twentyEightDue => test28dDate,
        _ => null,
      };

  /// Whole days a due break is overdue by, as of [today]; 0 when due today.
  int overdueDays(DateTime today) {
    final due = nextBreakDate;
    if (breakDue == null || due == null) return 0;
    final d = DateTime(today.year, today.month, today.day).difference(DateTime(due.year, due.month, due.day)).inDays;
    return d < 0 ? 0 : d;
  }
}

class CubeStats {
  const CubeStats({
    this.totalSets = 0,
    this.pending7d = 0,
    this.pending28d = 0,
    this.passed = 0,
    this.failed = 0,
    this.atRisk = 0,
    this.passRate,
  });

  final int totalSets;
  final int pending7d;
  final int pending28d;
  final int passed;
  final int failed;
  final int atRisk;

  /// Null until a 28-day break has happened: nothing crushed, no rate.
  final double? passRate;

  factory CubeStats.fromJson(Map<String, dynamic> j) => CubeStats(
        totalSets: jsonInt(j['totalSets']) ?? 0,
        pending7d: jsonInt(j['pending7d']) ?? 0,
        pending28d: jsonInt(j['pending28d']) ?? 0,
        passed: jsonInt(j['completedPassed']) ?? 0,
        failed: jsonInt(j['completedFailed']) ?? 0,
        atRisk: jsonInt(j['atRisk']) ?? 0,
        passRate: jsonDouble(j['passRate']),
      );

  int get due => pending7d + pending28d;
}

/// The create payload. No target strength is sent: the server takes it from
/// the grade, and a client-supplied fck is how a cube gets judged wrongly.
Map<String, dynamic> cubeCreatePayload({
  required String projectId,
  required String sampleCode,
  required String pourLocation,
  required String structureElement,
  required String grade,
  required String cementType,
  required String castDate,
  required String curingMethod,
  String? batchOrMixId,
  String? cementBrand,
  String? waterCementRatio,
  String? slumpMm,
  int cubeCount = 6,
  String? technicianName,
}) {
  String? blankToNull(String? s) => (s == null || s.trim().isEmpty) ? null : s.trim();
  double? num(String? s) => s == null ? null : double.tryParse(s.trim());
  return {
    'projectId': projectId,
    'sampleCode': sampleCode.trim(),
    'pourLocation': pourLocation.trim(),
    'structureElement': structureElement.trim(),
    'grade': grade,
    'cementType': cementType,
    'castDate': castDate,
    'curingMethod': curingMethod,
    'cubeCount': cubeCount,
    'mixType': 'design',
    if (blankToNull(batchOrMixId) != null) 'batchOrMixId': blankToNull(batchOrMixId),
    if (blankToNull(cementBrand) != null) 'cementBrand': blankToNull(cementBrand),
    if (num(waterCementRatio) != null) 'waterCementRatio': num(waterCementRatio),
    if (num(slumpMm) != null) 'slumpMm': num(slumpMm),
    if (blankToNull(technicianName) != null) 'technicianName': blankToNull(technicianName),
  };
}

/// The 7-day or 28-day break payload. The loads key follows the age.
Map<String, dynamic> cubeBreakPayload({
  required String age,
  required List<double> loadsKn,
  required String breakDate,
  String? technicianName,
  String? remarks,
}) =>
    {
      'breakDate': breakDate,
      if (age == '7d') 'loads7dKn': loadsKn else 'loads28dKn': loadsKn,
      if (technicianName != null && technicianName.trim().isNotEmpty) 'technicianName': technicianName.trim(),
      if (remarks != null && remarks.trim().isNotEmpty) 'remarks': remarks.trim(),
    };
