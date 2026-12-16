import 'dart:math' as math;

import '../../core/utils/json_parsers.dart';

/// The concrete cube register, as GET /qa/cube-tests sends it.
///
/// Mirrors frontend/src/pages/qa/cubeContract.ts so the website and the app
/// read a row the same way and send the same payloads. The server derives the
/// stage (backend/src/qa/cube-status.ts); the app never reconstructs it.

/// Crushing area of the standard 150 x 150 mm cube, in mm².
const cubeAreaMm2 = 22500;

/// Its volume, cm³: the register's density is weight / 3375 (8240 g → 2.441).
const cubeVolumeCm3 = 3375;

/// A 150 mm cube weighs 7.5 to 9 kg; outside these a digit was lost or doubled.
const cubeWeightMinG = 5000;
const cubeWeightMaxG = 12000;

/// The grades this project pours, which the cast form offers. The server
/// knows the others too; they are not poured on this job.
const cubeGrades = ['M25', 'M30'];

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

/// IS 456's verdict on one 28-day result (backend/src/qa/cube-acceptance.ts).
///
/// A set is not judged on its own mean against fck, which IS 456 never asks.
/// Its result counts toward a group of four per grade, whose mean has to reach
/// fck + 0.825σ or fck + 3, and must itself clear fck − 3 (cl. 16.1, Table 11
/// as amended). A cube more than 15% off the set's mean makes it invalid.
enum AcceptanceStatus { complies, groupFails, belowIndividual, pending, invalid, incomplete }

AcceptanceStatus? acceptanceStatusFrom(Object? raw) => switch (raw) {
      'complies' => AcceptanceStatus.complies,
      'group_fails' => AcceptanceStatus.groupFails,
      'below_individual' => AcceptanceStatus.belowIndividual,
      'pending' => AcceptanceStatus.pending,
      'invalid' => AcceptanceStatus.invalid,
      'incomplete' => AcceptanceStatus.incomplete,
      _ => null,
    };

class SampleAcceptance {
  const SampleAcceptance({required this.status, this.result, this.group, this.groupFilled, this.groupMean});

  final AcceptanceStatus status;

  /// The test result: the mean of the three cubes, MPa.
  final double? result;

  /// Its group of four within the grade, from 1.
  final int? group;

  /// Results in that group so far.
  final int? groupFilled;
  final double? groupMean;

  /// Null for a status this app does not know: shown as no verdict at all
  /// rather than guessed at.
  static SampleAcceptance? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final status = acceptanceStatusFrom(raw['status']);
    if (status == null) return null;
    return SampleAcceptance(
      status: status,
      result: jsonDouble(raw['result']),
      group: jsonInt(raw['group']),
      groupFilled: jsonInt(raw['groupFilled']),
      groupMean: jsonDouble(raw['groupMean']),
    );
  }

  bool get failing => status == AcceptanceStatus.groupFails || status == AcceptanceStatus.belowIndividual;
}

class GroupAcceptance {
  const GroupAcceptance({required this.number, required this.sampleIds, required this.mean, required this.complete, this.complies});

  final int number;
  final List<String> sampleIds;
  final double mean;
  final bool complete;

  /// Null until the group holds four results.
  final bool? complies;

  factory GroupAcceptance.fromJson(Map<String, dynamic> j) => GroupAcceptance(
        number: jsonInt(j['number']) ?? 0,
        sampleIds: jsonList(j['sampleIds']).whereType<String>().toList(),
        mean: jsonDouble(j['mean']) ?? 0,
        complete: j['complete'] == true,
        complies: j['complies'] is bool ? j['complies'] as bool : null,
      );
}

class GradeAcceptance {
  const GradeAcceptance({
    required this.grade,
    required this.fck,
    required this.sigma,
    required this.sigmaEstablished,
    required this.results,
    required this.groupMinMean,
    required this.individualMin,
    required this.groups,
    this.belowIndividual = 0,
    this.invalid = 0,
    this.incomplete = 0,
    required this.verdict,
  });

  final String grade;
  final double fck;
  final double sigma;

  /// From this grade's own thirty or more results, rather than Table 8.
  final bool sigmaEstablished;
  final int results;
  final double groupMinMean;
  final double individualMin;
  final List<GroupAcceptance> groups;
  final int belowIndividual;
  final int invalid;
  final int incomplete;

  /// 'complies', 'fails' or 'pending'.
  final String verdict;

  factory GradeAcceptance.fromJson(Map<String, dynamic> j) => GradeAcceptance(
        grade: j['grade'] as String? ?? '',
        fck: jsonDouble(j['fck']) ?? 0,
        sigma: jsonDouble(j['sigma']) ?? 0,
        sigmaEstablished: j['sigmaSource'] == 'established',
        results: jsonInt(j['results']) ?? 0,
        groupMinMean: jsonDouble(j['groupMinMean']) ?? 0,
        individualMin: jsonDouble(j['individualMin']) ?? 0,
        groups: jsonList(j['groups']).whereType<Map>().map((g) => GroupAcceptance.fromJson(Map<String, dynamic>.from(g))).toList(),
        belowIndividual: jsonInt(j['belowIndividual']) ?? 0,
        invalid: jsonInt(j['invalid']) ?? 0,
        incomplete: jsonInt(j['incomplete']) ?? 0,
        verdict: j['verdict'] as String? ?? 'pending',
      );

  int get groupsFailed => groups.where((g) => g.complies == false).length;

  /// Groups of four that missed the mean plus results under the individual minimum.
  int get failures => groupsFailed + belowIndividual;
}

/// The grades from GET /qa/cube-tests; none from an older server.
List<GradeAcceptance> acceptanceGrades(Object? payload) {
  final acceptance = payload is Map ? payload['acceptance'] : null;
  final grades = acceptance is Map ? acceptance['grades'] : null;
  return jsonList(grades).whereType<Map>().map((g) => GradeAcceptance.fromJson(Map<String, dynamic>.from(g))).toList();
}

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

/// One line of the handwritten register: a cube as weighed and crushed.
class RegisterCube {
  const RegisterCube({required this.n, this.weightG, this.densityGcc, this.loadKn, this.strengthNmm2});

  /// 1, 2 or 3.
  final int n;
  final double? weightG;
  final double? densityGcc;
  final double? loadKn;
  final double? strengthNmm2;

  static RegisterCube? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final n = jsonInt(raw['n']);
    if (n == null) return null;
    return RegisterCube(
      n: n,
      weightG: jsonDouble(raw['weightG']),
      densityGcc: jsonDouble(raw['densityGcc']),
      loadKn: jsonDouble(raw['loadKn']),
      strengthNmm2: jsonDouble(raw['strengthNmm2']),
    );
  }

  /// From the stored columns, for a server that does not send the lines.
  factory RegisterCube.of(int n, double? loadKn, double? weightG) => RegisterCube(
        n: n,
        weightG: weightG,
        densityGcc: cubeDensityGcc(weightG),
        loadKn: loadKn,
        strengthNmm2: loadKn != null && loadKn > 0 ? strengthMpa(loadKn) : null,
      );
}

/// A weight as typed: grams as the register writes it (8240) or kilograms
/// (8.24). No cube is under 50 g or over 50 kg, so the two cannot be confused.
/// The server applies the same rule.
({double? grams, String? error}) parseWeight(String typed) {
  final t = typed.trim().replaceAll(',', '');
  if (t.isEmpty) return (grams: null, error: null);
  final n = double.tryParse(t);
  if (n == null || n <= 0) return (grams: null, error: 'A weight, in grams');
  final g = ((n < 50 ? n * 1000 : n) * 10).round() / 10;
  if (g < cubeWeightMinG || g > cubeWeightMaxG) {
    return (grams: null, error: '${g.toStringAsFixed(0)} g is not a 150 mm cube');
  }
  return (grams: g, error: null);
}

/// g/cm³ to three places, as the register writes it.
double? cubeDensityGcc(double? weightG) {
  if (weightG == null || weightG <= 0) return null;
  return (weightG / cubeVolumeCm3 * 1000).round() / 1000;
}

/// "REG-024" for S.No 24: the book identifies a set by its S.No.
String registerSampleCode(int registerNo) => 'REG-${registerNo.toString().padLeft(3, '0')}';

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
    this.acceptance,
    this.registerNo,
    this.lines7d = const [],
    this.lines28d = const [],
    this.signedKipl7d = false,
    this.signedUeed7d = false,
    this.signedKipl28d = false,
    this.signedUeed28d = false,
    this.ctm7d,
    this.ctm28d,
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

  /// IS 456's verdict on the 28-day result; null until crushed at 28 days.
  final SampleAcceptance? acceptance;

  /// The handwritten register's S.No for this set.
  final int? registerNo;

  /// The register's three lines at each age: weight, density, load, strength.
  final List<RegisterCube> lines7d;
  final List<RegisterCube> lines28d;

  /// The register's signature columns, per day of testing.
  final bool signedKipl7d;
  final bool signedUeed7d;
  final bool signedKipl28d;
  final bool signedUeed28d;

  /// Whether the site CTM was in calibration on each break day:
  /// 'valid', 'expired', 'before_first' or 'none'; null before the break.
  final String? ctm7d;
  final String? ctm28d;

  /// "S.No 24 · REG-024 · M30", or without the S.No when the book has none.
  String get title => '${registerNo != null ? 'S.No $registerNo · ' : ''}$sampleCode · $grade';

  static List<RegisterCube> _lines(Map<String, dynamic> j, String age) {
    final sent = j['register'] is Map ? jsonList((j['register'] as Map)['cubes$age']) : const [];
    final parsed = sent.map(RegisterCube.fromJson).whereType<RegisterCube>().toList();
    if (parsed.length == 3) return parsed;
    return [
      for (var i = 1; i <= 3; i++) RegisterCube.of(i, jsonDouble(j['load$age${i}Kn']), jsonDouble(j['weight$age${i}G'])),
    ];
  }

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
        acceptance: SampleAcceptance.fromJson(j['acceptance']),
        registerNo: jsonInt(j['registerNo']),
        lines7d: _lines(j, '7d'),
        lines28d: _lines(j, '28d'),
        signedKipl7d: j['signedKipl7d'] == true,
        signedUeed7d: j['signedUeed7d'] == true,
        signedKipl28d: j['signedKipl28d'] == true,
        signedUeed28d: j['signedUeed28d'] == true,
        ctm7d: _ctmStatus(j, 'break7d'),
        ctm28d: _ctmStatus(j, 'break28d'),
      );

  static String? _ctmStatus(Map<String, dynamic> j, String key) {
    final ctm = j['ctm'];
    if (ctm is! Map) return null;
    final check = ctm[key];
    return check is Map ? check['status'] as String? : null;
  }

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
  String? registerNo,
}) {
  String? blankToNull(String? s) => (s == null || s.trim().isEmpty) ? null : s.trim();
  double? num(String? s) => s == null ? null : double.tryParse(s.trim());
  final sno = int.tryParse(registerNo?.trim() ?? '');
  return {
    'projectId': projectId,
    // The book identifies a set by its S.No; that will do for a sample code.
    'sampleCode': sampleCode.trim().isEmpty && sno != null ? registerSampleCode(sno) : sampleCode.trim(),
    if (sno != null) 'registerNo': sno,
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

/// The 7-day or 28-day break payload. The loads and weights keys follow the
/// age; each weight is its own cube's, in the order of the loads, and none are
/// sent when none were weighed.
Map<String, dynamic> cubeBreakPayload({
  required String age,
  required List<double> loadsKn,
  required String breakDate,
  String? technicianName,
  String? remarks,
  List<double?> weightsG = const [],
  bool? signedKipl,
  bool? signedUeed,
}) =>
    {
      'breakDate': breakDate,
      if (age == '7d') 'loads7dKn': loadsKn else 'loads28dKn': loadsKn,
      if (weightsG.any((w) => w != null)) (age == '7d' ? 'weights7dG' : 'weights28dG'): weightsG,
      if (technicianName != null && technicianName.trim().isNotEmpty) 'technicianName': technicianName.trim(),
      if (remarks != null && remarks.trim().isNotEmpty) 'remarks': remarks.trim(),
      if (signedKipl != null) 'signedKipl': signedKipl,
      if (signedUeed != null) 'signedUeed': signedUeed,
    };


/// A break on a CTM out of calibration, in words; null when it was in
/// calibration or not crushed.
String? calibrationProblem(String? status) => switch (status) {
      'expired' => 'The CTM\'s calibration had run out',
      'before_first' => 'Before the CTM\'s first calibration',
      'none' => 'No CTM calibration recorded',
      _ => null,
    };

/// The site lab's compression testing machine, as GET /qa/equipment sends it.
class LabCtm {
  const LabCtm({required this.name, this.make, this.capacityKn, required this.level, this.daysLeft, this.validUntil, this.calibrations = 0});

  final String name;
  final String? make;
  final double? capacityKn;

  /// 'ok', 'due' (within a month), 'expired' or 'none'.
  final String level;
  final int? daysLeft;
  final String? validUntil;
  final int calibrations;

  static LabCtm? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final now = raw['now'] is Map ? raw['now'] as Map : const {};
    final cal = now['calibration'] is Map ? now['calibration'] as Map : const {};
    return LabCtm(
      name: raw['name'] as String? ?? 'Compression testing machine',
      make: raw['make'] as String?,
      capacityKn: jsonDouble(raw['capacityKn']),
      level: now['level'] as String? ?? 'none',
      daysLeft: jsonInt(now['daysLeft']),
      validUntil: cal['validUntil'] as String?,
      calibrations: jsonList(raw['calibrations']).length,
    );
  }

  /// The site CTM: the first active one in the list.
  static LabCtm? site(Object? list) {
    for (final m in jsonList(list)) {
      if (m is Map && m['kind'] == 'ctm' && m['active'] != false) return fromJson(m);
    }
    return null;
  }

  String get statusText => switch (level) {
        'ok' => 'In calibration to ${_ddmmyyyy(validUntil)}',
        'due' => 'Calibration runs out ${_ddmmyyyy(validUntil)} ($daysLeft d)',
        'expired' => 'Calibration ran out ${_ddmmyyyy(validUntil)}',
        _ => 'No calibration recorded',
      };
}

String _ddmmyyyy(String? iso) => iso == null || iso.length < 10 ? '—' : '${iso.substring(8, 10)}/${iso.substring(5, 7)}/${iso.substring(0, 4)}';

/// A grade's strength dial: the latest IS 456 group's mean against its two
/// limits (red below fck − 3, amber below the group minimum, green beyond).
class StrengthMeter {
  const StrengthMeter({
    required this.grade,
    required this.fck,
    required this.individualMin,
    required this.groupMin,
    this.mean,
    this.filled = 0,
    this.group,
  });

  final String grade;
  final double fck;
  final double individualMin;
  final double groupMin;
  final double? mean;
  final int filled;
  final int? group;

  /// The dial runs from fck − 10 to fck + 15.
  double get min => fck - 10;
  double get max => fck + 15;
  double at(double v) => ((v - min) / (max - min)).clamp(0.0, 1.0).toDouble();

  /// 'good', 'watch', 'low' or 'unknown'.
  String get level => mean == null ? 'unknown' : mean! < individualMin ? 'low' : mean! < groupMin ? 'watch' : 'good';

  /// From the server's acceptance where the grade has results; Table 8's
  /// assumed σ (4 for M25, 5 for M30) before it does.
  factory StrengthMeter.of(String grade, GradeAcceptance? a) {
    final fck = a?.fck ?? (double.tryParse(grade.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0);
    final sigma = fck <= 15 ? 3.5 : fck <= 25 ? 4.0 : 5.0;
    final half = (0.825 * sigma * 2).round() / 2;
    final last = a == null || a.groups.isEmpty ? null : a.groups.last;
    return StrengthMeter(
      grade: grade,
      fck: fck,
      individualMin: a?.individualMin ?? fck - 3,
      groupMin: a?.groupMinMean ?? math.max(fck + 3, fck + half),
      mean: last?.mean,
      filled: last?.sampleIds.length ?? 0,
      group: last?.number,
    );
  }
}
