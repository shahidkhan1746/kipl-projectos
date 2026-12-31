import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../../core/api/endpoints.dart';
import '../../core/auth/auth_provider.dart';
import '../../core/sync/sync_service.dart';
import '../../core/utils/json_parsers.dart';

/// A machine or vehicle that takes diesel from the site store.
class FuelMachine {
  final String id;
  final String name;
  final bool hired;

  /// A staff member's own vehicle, given diesel as an allowance (Rinku's car).
  /// Not plant: no meter is asked for.
  final bool staff;

  /// The hire firm, or for a staff vehicle the person it belongs to.
  final String? ownerName;
  final String? operator;
  final String meterUnit;

  /// An hour meter that reads hours and minutes, like the DG panel ("1094 hrs
  /// 48 min"). Other hour meters, the excavators', read decimal hours (7644.5).
  final bool meterMinutes;
  final String fuelType;
  final bool active;

  const FuelMachine({
    required this.id,
    required this.name,
    this.hired = false,
    this.staff = false,
    this.ownerName,
    this.operator,
    this.meterUnit = 'hours',
    this.meterMinutes = false,
    this.fuelType = 'diesel',
    this.active = true,
  });

  bool get usesKm => meterUnit == 'km';

  /// Entered and shown as hours and minutes: the DG panel.
  bool get usesMinutes => !usesKm && meterMinutes;

  /// 'km', 'hm' (hours and minutes) or 'hours' (decimal): a reading typed for one is wrong for another.
  String get meterKind => usesKm ? 'km' : (usesMinutes ? 'hm' : 'hours');

  /// "Own · Rinku", "Hired · Wani Infra" or "Staff allowance · Rinku".
  String get subtitle => hired
      ? 'Hired · ${ownerName ?? 'firm not named'}'
      : staff
          ? 'Staff allowance · ${ownerName ?? operator ?? 'not named'}'
          : (operator == null || operator!.isEmpty ? 'Own' : 'Own · $operator');

  factory FuelMachine.fromJson(Map<String, dynamic> json) => FuelMachine(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? 'Machine',
        hired: json['ownership'] == 'hired',
        staff: json['ownership'] == 'staff',
        ownerName: json['ownerName'] as String?,
        operator: json['operator'] as String?,
        meterUnit: json['meterUnit'] as String? ?? 'hours',
        // The previous server sends no setting: the name decides, so the DG set is never taken for decimal hours.
        meterMinutes: json['meterMinutes'] as bool? ?? readsLikeGenerator('${json['name'] ?? ''} ${json['kind'] ?? ''}'),
        fuelType: json['fuelType'] as String? ?? 'diesel',
        active: json['active'] as bool? ?? true,
      );
}

/// One line of the register: what moved, and the stock after it.
class FuelEntryRow {
  final String id;
  final String entryType; // receipt | issue | adjustment
  final String fuelType; // diesel | petrol
  final String date;
  final double litres;
  final double balance;
  final String? machineId;
  final String? logbookMachine;
  final String? operator;
  final double? meterReading;
  final String? supplier;
  final String? remarks;
  final String? recordedBy;
  final bool fromLogbook;

  const FuelEntryRow({
    required this.id,
    required this.entryType,
    this.fuelType = 'diesel',
    required this.date,
    required this.litres,
    required this.balance,
    this.machineId,
    this.logbookMachine,
    this.operator,
    this.meterReading,
    this.supplier,
    this.remarks,
    this.recordedBy,
    this.fromLogbook = false,
  });

  bool get isIssue => entryType == 'issue';
  bool get isOut => isIssue || litres < 0;

  factory FuelEntryRow.fromJson(Map<String, dynamic> json) => FuelEntryRow(
        id: json['id'] as String? ?? '',
        entryType: json['entryType'] as String? ?? 'issue',
        fuelType: json['fuelType'] as String? ?? 'diesel',
        date: (json['date'] as String? ?? '').split('T').first,
        litres: jsonDouble(json['litres']) ?? 0,
        balance: jsonDouble(json['balance']) ?? 0,
        machineId: json['machineId'] as String?,
        logbookMachine: json['logbookMachine'] as String?,
        operator: json['operator'] as String?,
        meterReading: jsonDouble(json['meterReading']),
        supplier: json['supplier'] as String?,
        remarks: json['remarks'] as String?,
        recordedBy: json['recordedByName'] as String?,
        fromLogbook: json['fleetLogId'] != null,
      );
}

/// A machine's month: how much it took and, when the meter allows, its burn.
class MachineUse {
  final String machineId;
  final String name;
  final bool hired;

  /// A staff member's own vehicle: listed apart from the machines.
  final bool staff;
  final String? ownerName;
  final String? operator;
  final String fuelType;
  final double litres;
  final int fills;
  final double? rate;
  final String rateBasis;
  final String unit;

  const MachineUse({
    required this.machineId,
    required this.name,
    this.hired = false,
    this.staff = false,
    this.ownerName,
    this.operator,
    this.fuelType = 'diesel',
    required this.litres,
    required this.fills,
    this.rate,
    this.rateBasis = '',
    this.unit = 'hr',
  });

  /// "6.4 L/hr" for plant; "3.5 km/L" for a vehicle on an odometer, its mileage.
  String? get rateLabel => rate == null ? null : unit == 'km' ? '$rate km/L' : '$rate L/$unit';

  /// Plant is read in litres per hour; vehicles on an odometer (tippers,
  /// cars) in km per litre, the way a driver reads mileage.
  factory MachineUse.fromJson(Map<String, dynamic> json) {
    final km = json['meterUnit'] == 'km';
    final meter = jsonDouble(json[km ? 'kmPerLitre' : 'meterRate']);
    final logbook = jsonDouble(json[km ? 'logbookKmPerLitre' : 'logbookRate']);
    final fills = (json['fills'] as num?)?.toInt() ?? 0;
    // Readings were taken, but one is not enough: it takes two fills to measure between.
    final oneReading = fills - ((json['fillsWithoutMeter'] as num?)?.toInt() ?? fills) == 1;
    return MachineUse(
      machineId: json['machineId'] as String? ?? '',
      name: json['name'] as String? ?? 'Machine',
      hired: json['ownership'] == 'hired',
      staff: json['ownership'] == 'staff',
      ownerName: json['ownerName'] as String?,
      operator: json['operator'] as String?,
      fuelType: json['fuelType'] as String? ?? 'diesel',
      litres: jsonDouble(json['litres']) ?? 0,
      fills: fills,
      rate: meter ?? logbook,
      unit: km ? 'km' : 'hr',
      rateBasis: meter != null
          ? (km ? 'mileage from the odometer' : 'from meter readings')
          : logbook != null
              ? 'from logbook ${km ? 'km' : 'hours'}, if every day is logged'
              : fills > 0
                  ? (oneReading
                      ? 'one ${km ? 'odometer' : 'hour meter'} reading so far; the next gives the ${km ? 'mileage' : 'burn'}'
                      : 'record the ${km ? 'odometer' : 'hour meter'} at each fill')
                  : '',
    );
  }
}

/// The advance held with the filling station, as the server works it out:
/// payments in, diesel taken (purchases in the register and deliveries from
/// before it), and what is left.
class PumpSummary {
  /// The station a payment from this card is booked to.
  final String? supplierId;
  final String supplierName;
  final double? rate;
  final double paid;
  final double taken;
  final double litresTaken;
  final double balance;
  final int? balanceLitres;
  final double? daysCovered;

  /// 'overdrawn', 'low' or null.
  final String? warning;
  final String? lastPaymentDate;
  final double? lastPaymentAmount;
  final String? lastPaymentMode;
  final String? lastPaymentReference;
  final int payments;

  const PumpSummary({
    this.supplierId,
    required this.supplierName,
    this.rate,
    required this.paid,
    required this.taken,
    required this.litresTaken,
    required this.balance,
    this.balanceLitres,
    this.daysCovered,
    this.warning,
    this.lastPaymentDate,
    this.lastPaymentAmount,
    this.lastPaymentMode,
    this.lastPaymentReference,
    this.payments = 0,
  });

  /// The share of everything paid that is still unused, 0 to 1.
  double get unused => paid > 0 ? (balance / paid).clamp(0.0, 1.0) : 0;

  static PumpSummary? fromJson(Map<String, dynamic>? json) {
    if (json == null) return null;
    final supplier = json['supplier'] as Map? ?? {};
    final last = json['lastPayment'] as Map?;
    return PumpSummary(
      supplierId: supplier['id'] as String?,
      supplierName: supplier['name'] as String? ?? 'The pump',
      rate: jsonDouble(supplier['rate']),
      paid: jsonDouble(json['paid']) ?? 0,
      taken: jsonDouble(json['taken']) ?? 0,
      litresTaken: jsonDouble(json['litresTaken']) ?? 0,
      balance: jsonDouble(json['balance']) ?? 0,
      balanceLitres: (json['balanceLitres'] as num?)?.toInt(),
      daysCovered: jsonDouble(json['daysCovered']),
      warning: json['warning'] as String?,
      lastPaymentDate: last?['date'] as String?,
      lastPaymentAmount: jsonDouble(last?['amount']),
      lastPaymentMode: last?['mode'] as String?,
      lastPaymentReference: last?['reference'] as String?,
      payments: [for (final l in (json['lines'] as List? ?? [])) if ((l as Map)['kind'] == 'payment') l].length,
    );
  }
}

/// "₹4,42,148", grouped the Indian way.
String rupeesLabel(double v) {
  final grouped = litresLabel(v.abs().roundToDouble()); // "4,42,148 L"
  return '${v < 0 ? '−' : ''}₹${grouped.substring(0, grouped.length - 2)}';
}

/// What the advance means in days of diesel, or why it needs attention. Worded as the website words it.
String pumpStatusText(PumpSummary pump) {
  if (pump.warning == 'overdrawn') {
    return 'More diesel taken than paid for: ${rupeesLabel(-pump.balance)} owed to ${pump.supplierName}. Pay before the next delivery.';
  }
  if (pump.balanceLitres == null) return 'Set the pump rate to see how much diesel the advance buys.';
  final paidFor = 'About ${litresLabel(pump.balanceLitres!.toDouble())} of diesel paid for';
  final days = pump.daysCovered;
  if (days == null) return '$paidFor.';
  if (pump.warning == 'low') return '$paidFor: only ${_plain(days)} days at the recent rate. Top up the advance.';
  return '$paidFor: about ${days.floor()} days at the recent rate.';
}

class DieselState {
  final String fuelType;
  final bool isLoading;
  final bool isSubmitting;
  final List<FuelMachine> machines;
  final List<FuelEntryRow> entries;
  final List<MachineUse> machineUse;
  final double stockNow;
  final double openingStock;
  final double receivedThisMonth;
  final double issuedThisMonth;

  /// Fuel put into hired machines this month, by hire firm.
  final Map<String, double> hiredByFirm;

  /// Fuel given to staff for their own vehicles this month, by person.
  final Map<String, double> staffByPerson;
  final List<String> warnings;

  /// Litres issued per day recently (the last [coverWindowDays] days), and
  /// how many days the stock lasts at that rate. Null when nothing was issued.
  final double? dailyAverage;
  final double? daysOfCover;
  final int coverWindowDays;

  /// The site's date as the server sees it (yyyy-MM-dd), for "runs out around".
  final String? today;

  /// The advance with the usual pump; null for petrol or until one is listed.
  final PumpSummary? pump;
  final String? message;
  final String? error;

  const DieselState({
    this.fuelType = 'diesel',
    this.isLoading = false,
    this.isSubmitting = false,
    this.machines = const [],
    this.entries = const [],
    this.machineUse = const [],
    this.stockNow = 0,
    this.openingStock = 0,
    this.receivedThisMonth = 0,
    this.issuedThisMonth = 0,
    this.hiredByFirm = const {},
    this.staffByPerson = const {},
    this.warnings = const [],
    this.dailyAverage,
    this.daysOfCover,
    this.coverWindowDays = 0,
    this.today,
    this.pump,
    this.message,
    this.error,
  });

  bool get isPetrol => fuelType == 'petrol';
  String get fuelNoun => isPetrol ? 'petrol' : 'diesel';
  String get capitalizedFuelNoun => isPetrol ? 'Petrol' : 'Diesel';

  FuelMachine? machine(String? id) {
    for (final m in machines) {
      if (m.id == id) return m;
    }
    return null;
  }

  DieselState copyWith({
    String? fuelType,
    bool? isLoading,
    bool? isSubmitting,
    List<FuelMachine>? machines,
    List<FuelEntryRow>? entries,
    List<MachineUse>? machineUse,
    double? stockNow,
    double? openingStock,
    double? receivedThisMonth,
    double? issuedThisMonth,
    Map<String, double>? hiredByFirm,
    Map<String, double>? staffByPerson,
    List<String>? warnings,
    double? dailyAverage,
    double? daysOfCover,
    int? coverWindowDays,
    String? today,
    PumpSummary? pump,
    String? message,
    String? error,
  }) =>
      DieselState(
        fuelType: fuelType ?? this.fuelType,
        isLoading: isLoading ?? this.isLoading,
        isSubmitting: isSubmitting ?? this.isSubmitting,
        machines: machines ?? this.machines,
        entries: entries ?? this.entries,
        machineUse: machineUse ?? this.machineUse,
        stockNow: stockNow ?? this.stockNow,
        openingStock: openingStock ?? this.openingStock,
        receivedThisMonth: receivedThisMonth ?? this.receivedThisMonth,
        issuedThisMonth: issuedThisMonth ?? this.issuedThisMonth,
        hiredByFirm: hiredByFirm ?? this.hiredByFirm,
        staffByPerson: staffByPerson ?? this.staffByPerson,
        warnings: warnings ?? this.warnings,
        dailyAverage: dailyAverage ?? this.dailyAverage,
        daysOfCover: daysOfCover ?? this.daysOfCover,
        coverWindowDays: coverWindowDays ?? this.coverWindowDays,
        today: today ?? this.today,
        pump: pump ?? this.pump,
        message: message,
        error: error,
      );
}

/// A generator's panel reads hours and minutes: DG set, genset, generator.
bool readsLikeGenerator(String name) => RegExp(r'\b(dg|d\.g|gen-?sets?|generators?)\b', caseSensitive: false).hasMatch(name);

/// The DG panel reads hours and minutes ("1094 hrs 48 min"); the reading is
/// kept as decimal hours (1094.8) for the arithmetic. Two decimal places keep
/// every minute exactly.
double joinHours(int hours, int minutes) => ((hours + minutes / 60) * 100).round() / 100;

/// 1094.8 -> (1094, 48).
(int, int) splitHours(double v) {
  final total = (v * 60).round();
  return (total ~/ 60, total % 60);
}

/// As the meter shows it: "1094 h 48 min" for the DG panel ([minutes]),
/// "7644.5 h" for the other hour meters, "41445 km" for an odometer. With no
/// known meter (a logbook vehicle not on the machine list), the plain number:
/// it may be km, and must not be turned into hours.
String meterLabel(double v, {required bool? km, bool minutes = false}) {
  final plain = v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toString();
  if (km == null) return plain;
  if (km) return '$plain km';
  if (!minutes) return '$plain h';
  final (h, m) = splitHours(v);
  return '$h h $m min';
}

/// "1,234.5 L"
String litresLabel(double v) {
  final rounded = v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(1);
  final parts = rounded.split('.');
  final digits = parts.first.replaceFirst('-', '');
  final buf = StringBuffer(v < 0 ? '-' : '');
  // Indian grouping: last three digits, then pairs.
  if (digits.length <= 3) {
    buf.write(digits);
  } else {
    final head = digits.substring(0, digits.length - 3);
    final tail = digits.substring(digits.length - 3);
    final pairs = <String>[];
    for (var i = head.length; i > 0; i -= 2) {
      pairs.insert(0, head.substring(i - 2 < 0 ? 0 : i - 2, i));
    }
    buf.write('${pairs.join(',')},$tail');
  }
  if (parts.length > 1) buf.write('.${parts[1]}');
  return '${buf.toString()} L';
}

/// The dial runs from empty to this many days of diesel; beyond it reads "10+".
const gaugeDays = 10.0;

/// How worried to be about the stock: under 2 days is low (buy now), under 4
/// is worth watching. The same bands as the website's dial.
enum CoverLevel { low, watch, good, unknown }

CoverLevel coverLevel(double? days) {
  if (days == null) return CoverLevel.unknown;
  if (days < 2) return CoverLevel.low;
  return days < 4 ? CoverLevel.watch : CoverLevel.good;
}

String coverLevelLabel(CoverLevel level, {String fuel = 'diesel'}) => switch (level) {
      CoverLevel.low => fuel == 'petrol' ? 'Buy petrol now' : 'Buy diesel now',
      CoverLevel.watch => 'Running low',
      CoverLevel.good => 'Healthy',
      CoverLevel.unknown => 'No recent issues',
    };

/// 1.7 -> "1.7", 2.0 -> "2".
String _plain(double v) => v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(1);

const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

/// "About 1.7 days at 180 L a day: runs out around 25 Nov", or why there is
/// no estimate. Worded as the website words it.
String coverText({double? dailyAverage, double? daysOfCover, int windowDays = 0, String? today, String fuel = 'diesel'}) {
  if (dailyAverage == null || daysOfCover == null) {
    final noun = fuel == 'petrol' ? 'petrol' : 'diesel';
    return windowDays > 0
        ? 'No $noun issued in the last $windowDays days, so no rate to go on'
        : 'Nothing recorded yet';
  }
  final days = '${_plain(daysOfCover)} day${daysOfCover == 1 ? '' : 's'}';
  final base = DateTime.tryParse(today ?? '');
  if (base == null) return 'About $days at ${litresLabel(dailyAverage)} a day';
  final runOut = DateTime.utc(base.year, base.month, base.day + daysOfCover.floor());
  return 'About $days at ${litresLabel(dailyAverage)} a day: '
      'runs out around ${runOut.day} ${_months[runOut.month - 1]}';
}

/// Filters API register warnings down to those belonging to [fuel].
List<Map<String, dynamic>> warningsForFuel(List raw, List rawMachines, String fuel) {
  final fuelOf = <String, String>{
    for (final m in rawMachines.whereType<Map>())
      if (m['id'] is String) m['id'] as String: (m['fuelType'] as String?) ?? 'diesel',
  };
  final out = <Map<String, dynamic>>[];
  for (final w in raw.whereType<Map<String, dynamic>>()) {
    switch (w['kind']) {
      case 'negative_stock':
      case 'unpriced_receipts':
        if (((w['fuelType'] as String?) ?? 'diesel') == fuel) out.add(w);
      case 'meter_backwards':
        if ((fuelOf[w['machineId']] ?? 'diesel') == fuel) out.add(w);
      case 'no_meter':
        final list = [
          for (final m in (w['machines'] as List? ?? []).whereType<Map>())
            if ((fuelOf[m['machineId']] ?? 'diesel') == fuel) m,
        ];
        if (list.isNotEmpty) out.add({...w, 'machines': list});
      case 'unlisted_machine':
        if (fuel == 'diesel') out.add(w);
      default:
        if (fuel == 'diesel') out.add(w);
    }
  }
  return out;
}

/// The register's warnings, in words, from the summary the API sends.
List<String> describeWarnings(List raw, {String fuel = 'diesel'}) => [
      for (final w in raw.whereType<Map<String, dynamic>>())
        switch (w['kind']) {
          'negative_stock' =>
            'Stock goes below zero (${litresLabel(jsonDouble(w['balance']) ?? 0)}) on ${w['date']}. A purchase is missing or an issue is wrong.',
          'no_meter' =>
            'No meter reading at any fill for ${[for (final m in (w['machines'] as List? ?? [])) (m as Map)['name']].join(', ')}, so their consumption cannot be checked.',
          'meter_backwards' =>
            '${w['name']}: meter reads ${meterLabel(jsonDouble(w['reading']) ?? 0, km: w['meterUnit'] == 'km', minutes: w['meterMinutes'] as bool? ?? readsLikeGenerator('${w['name']}'))} on ${w['date']}, '
                'lower than ${meterLabel(jsonDouble(w['previous']) ?? 0, km: w['meterUnit'] == 'km', minutes: w['meterMinutes'] as bool? ?? readsLikeGenerator('${w['name']}'))} before it.',
          'unpriced_receipts' =>
            '${w['count']} purchase${w['count'] == 1 ? '' : 's'} this month (${litresLabel(jsonDouble(w['litres']) ?? 0)}) without a rate. Enter the rate on the website so the ${(w['fuelType'] as String?) ?? fuel} can be costed.',
          'unlisted_machine' =>
            '${litresLabel(jsonDouble(w['litres']) ?? 0)} went to "${w['logbookMachine']}", which is not on the machine list.',
          _ => 'Check the register.',
        },
    ];

/// The API's register (GET /fuel) as the screen's state for [fuel] ('diesel' or 'petrol').
DieselState parseRegister(Map<String, dynamic> data, {String fuel = 'diesel'}) {
  final summary = data['summary'] as Map<String, dynamic>? ?? {};
  final stock = (summary['stock'] as Map?)?[fuel] as Map? ?? {};
  final totals = (summary['totals'] as Map?)?[fuel] as Map? ?? {};
  final cover = (summary['cover'] as Map?)?[fuel] as Map? ?? {};
  final rawMachines = data['machines'] as List? ?? [];
  final fuelOf = <String, String>{
    for (final m in rawMachines.whereType<Map>())
      if (m['id'] is String) m['id'] as String: (m['fuelType'] as String?) ?? 'diesel',
  };
  final rawMachineUse = summary['machines'] as List? ?? [];
  final filteredMachineUse = [
    for (final m in rawMachineUse.whereType<Map<String, dynamic>>())
      if (((m['fuelType'] as String?) ?? fuelOf[m['machineId']] ?? 'diesel') == fuel)
        MachineUse.fromJson(m),
  ];

  // Live API responses include ownership on every summary.machines row so hired
  // and staff totals isolate cleanly per fuel; minimal fixture payloads that
  // only pass summary.hiredOwners / summary.staff still parse under diesel.
  final hasMachineOwnership =
      rawMachineUse.whereType<Map>().any((m) => m['ownership'] != null);
  final Map<String, double> hiredByFirm;
  final Map<String, double> staffByPerson;
  if (hasMachineOwnership) {
    hiredByFirm = <String, double>{};
    staffByPerson = <String, double>{};
    for (final u in filteredMachineUse) {
      if (u.litres <= 0) continue;
      if (u.hired) {
        final key = (u.ownerName ?? '').trim().isNotEmpty ? u.ownerName!.trim() : 'Hire firm';
        hiredByFirm[key] = (hiredByFirm[key] ?? 0) + u.litres;
      } else if (u.staff) {
        final owner = (u.ownerName ?? '').trim();
        final op = (u.operator ?? '').trim();
        final key = owner.isNotEmpty ? owner : (op.isNotEmpty ? op : 'Staff member');
        staffByPerson[key] = (staffByPerson[key] ?? 0) + u.litres;
      }
    }
  } else if (fuel == 'diesel') {
    hiredByFirm = {
      for (final o in (summary['hiredOwners'] as List? ?? []))
        (o as Map)['ownerName'] as String? ?? 'Hire firm':
            jsonDouble(o['litres']) ?? 0,
    };
    staffByPerson = {
      for (final p in (summary['staff'] as List? ?? []))
        (p as Map)['person'] as String? ?? 'Staff member': jsonDouble(p['litres']) ?? 0,
    };
  } else {
    hiredByFirm = const {};
    staffByPerson = const {};
  }

  return DieselState(
    fuelType: fuel,
    machines: [
      for (final m in rawMachines.whereType<Map<String, dynamic>>())
        if (((m['fuelType'] as String?) ?? 'diesel') == fuel) FuelMachine.fromJson(m),
    ],
    // Newest first on a phone: the last fill is what people look for.
    entries: [
      for (final e in (data['entries'] as List? ?? []).reversed.whereType<Map<String, dynamic>>())
        if (((e['fuelType'] as String?) ?? fuelOf[e['machineId']] ?? 'diesel') == fuel)
          FuelEntryRow.fromJson(e),
    ],
    machineUse: filteredMachineUse,
    stockNow: jsonDouble(stock['now']) ?? 0,
    openingStock: jsonDouble(stock['opening']) ?? 0,
    receivedThisMonth: jsonDouble(totals['received']) ?? 0,
    issuedThisMonth: jsonDouble(totals['issued']) ?? 0,
    hiredByFirm: hiredByFirm,
    staffByPerson: staffByPerson,
    warnings: describeWarnings(warningsForFuel(summary['warnings'] as List? ?? [], rawMachines, fuel), fuel: fuel),
    dailyAverage: jsonDouble(cover['dailyAverage']),
    daysOfCover: jsonDouble(cover['daysOfCover']),
    coverWindowDays: (cover['windowDays'] as num?)?.toInt() ?? 0,
    today: data['today'] as String?,
    pump: fuel == 'diesel' ? PumpSummary.fromJson(data['pump'] as Map<String, dynamic>?) : null,
  );
}

String _iso(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

final dieselProvider =
    StateNotifierProvider<DieselNotifier, DieselState>((ref) {
  final dio = ref.watch(dioProvider);
  final user = ref.watch(currentUserProvider);
  final syncService = ref.watch(syncServiceProvider.notifier);
  return DieselNotifier(dio, user?.projectId, user?.name, syncService, fuelType: 'diesel');
});

final petrolProvider =
    StateNotifierProvider<DieselNotifier, DieselState>((ref) {
  final dio = ref.watch(dioProvider);
  final user = ref.watch(currentUserProvider);
  final syncService = ref.watch(syncServiceProvider.notifier);
  return DieselNotifier(dio, user?.projectId, user?.name, syncService, fuelType: 'petrol');
});

class DieselNotifier extends StateNotifier<DieselState> {
  final Dio _dio;
  final String? _projectId;
  final String? _userName;
  final SyncService _syncService;
  final String fuelType;

  DieselNotifier(
    this._dio,
    this._projectId,
    this._userName,
    this._syncService, {
    String fuelType = 'diesel',
  })  : fuelType = fuelType == 'petrol' ? 'petrol' : 'diesel',
        super(DieselState(fuelType: fuelType == 'petrol' ? 'petrol' : 'diesel')) {
    init();
  }

  String? get userName => _userName;

  /// A link to [month]'s report as a PDF (month as YYYY-MM), for the phone's
  /// browser to download. It works for ten minutes. On failure, [error] says
  /// why in the server's words, or that there was no answer.
  Future<({String? url, String? error})> reportLink(String month) async {
    if (_projectId == null || _projectId.isEmpty) {
      return (url: null, error: 'Your project assignment is missing. Contact an administrator.');
    }
    try {
      final response = await _dio.get(ApiEndpoints.fuelReportLink, queryParameters: {
        'projectId': _projectId,
        'month': month,
        'fuel': fuelType,
      });
      final data = response.data as Map?;
      // Joined to the address this app already reaches the API at, so the link
      // works whatever the server takes its own address to be.
      final path = data?['path'] as String?;
      final url = path != null && path.isNotEmpty
          ? '${_dio.options.baseUrl.replaceAll(RegExp(r'/+$'), '')}/$path'
          : data?['url'] as String?;
      if (url == null || url.isEmpty) return (url: null, error: 'The server sent no link. Try again.');
      return (url: url, error: null);
    } on DioException catch (e) {
      return (url: null, error: dioErrorMessage(e, 'Could not get the report. Check the connection and try again.'));
    }
  }

  /// This month so far.
  Future<void> init() async {
    state = state.copyWith(isLoading: true);
    if (_projectId == null || _projectId.isEmpty) {
      state = state.copyWith(
        isLoading: false,
        error: 'Your project assignment is missing. Contact an administrator.',
      );
      return;
    }
    final today = DateTime.now();
    try {
      final response = await _dio.get(ApiEndpoints.fuel, queryParameters: {
        'projectId': _projectId,
        'from': _iso(DateTime(today.year, today.month, 1)),
        'to': _iso(today),
      });
      state = parseRegister(response.data as Map<String, dynamic>, fuel: fuelType);
    } on DioException catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: dioErrorMessage(e, 'Could not load the $fuelType register.'),
      );
    } catch (e) {
      state = state.copyWith(
          isLoading: false, error: 'Could not load the $fuelType register: $e');
    }
  }

  /// A payment to the pump, with its bank receipt if one was picked: the
  /// receipt goes up first, so a payment is never saved pointing at a file
  /// that failed. Online only: money is not queued on a phone to be sent later.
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
    if (_projectId == null || _projectId.isEmpty) {
      state = state.copyWith(error: 'Your project assignment is missing. Contact an administrator.');
      return false;
    }
    state = state.copyWith(isSubmitting: true);
    try {
      String? receiptUrl;
      if (receiptPath != null) {
        final upload = await _dio.post(ApiEndpoints.fuelPaymentUpload,
            data: FormData.fromMap({
              'file': await MultipartFile.fromFile(receiptPath,
                  filename: 'pump_payment_${DateTime.now().millisecondsSinceEpoch}${_extension(receiptPath)}'),
            }));
        receiptUrl = (upload.data as Map?)?['url'] as String?;
        if (receiptUrl == null) {
          state = state.copyWith(
              isSubmitting: false, error: 'The receipt did not upload, so the payment was not saved. Try again.');
          return false;
        }
      }
      final response = await _dio.post(ApiEndpoints.fuelPayments, data: {
        'projectId': _projectId,
        // The station shown on the card, not whichever is the default when this arrives.
        if (supplierId != null) 'supplierId': supplierId,
        // Same key on a retry after a lost reply, so the payment is saved once.
        if (requestKey != null) 'requestKey': requestKey,
        'date': date,
        'amount': amount,
        if (mode != null) 'mode': mode,
        if (reference != null && reference.trim().isNotEmpty) 'reference': reference.trim(),
        if (remarks != null && remarks.trim().isNotEmpty) 'remarks': remarks.trim(),
        if (receiptUrl != null) 'receiptUrl': receiptUrl,
      });
      final warnings = [
        for (final w in ((response.data as Map?)?['warnings'] as List? ?? [])) (w as Map)['message'] as String? ?? '',
      ].where((w) => w.isNotEmpty).toList();
      await init();
      state = state.copyWith(
        isSubmitting: false,
        message: warnings.isEmpty ? 'Payment saved to the pump account.' : 'Payment saved. ${warnings.join(' ')}',
      );
      return true;
    } on DioException catch (error) {
      state = state.copyWith(
        isSubmitting: false,
        error: shouldQueueOffline(error)
            ? 'No connection. Payments are saved online only; try again when there is signal.'
            : dioErrorMessage(error, 'Could not save the payment.'),
      );
      return false;
    } catch (e) {
      state = state.copyWith(isSubmitting: false, error: 'Could not save the payment: $e');
      return false;
    }
  }

  static String _extension(String path) {
    final dot = path.lastIndexOf('.');
    return dot < 0 || dot < path.lastIndexOf('/') ? '.jpg' : path.substring(dot).toLowerCase();
  }

  /// Saves an issue or a receipt. Queued on the phone when there is no signal.
  Future<bool> submit(Map<String, dynamic> payload) async {
    state = state.copyWith(isSubmitting: true);
    if (_projectId == null || _projectId.isEmpty) {
      state = state.copyWith(
        isSubmitting: false,
        error: 'Your project assignment is missing. Contact an administrator.',
      );
      return false;
    }
    payload['projectId'] = _projectId;
    try {
      final response = await _dio.post(ApiEndpoints.fuelEntries, data: payload);
      final warnings = [
        for (final w in ((response.data as Map?)?['warnings'] as List? ?? []))
          (w as Map)['message'] as String? ?? '',
      ].where((w) => w.isNotEmpty).toList();
      await init();
      state = state.copyWith(
        isSubmitting: false,
        message: warnings.isEmpty
            ? 'Saved to the $fuelType register.'
            : 'Saved. ${warnings.join(' ')}',
      );
      return true;
    } on DioException catch (error) {
      if (shouldQueueOffline(error)) {
        final queued = await _syncService.enqueue(
          endpoint: ApiEndpoints.fuelEntries,
          payload: payload,
        );
        state = state.copyWith(
          isSubmitting: false,
          message: queued
              ? 'Saved on the phone. It goes into the register once connected.'
              : null,
          error: queued
              ? null
              : 'Could not save offline — you may have been signed out. Reconnect and try again.',
        );
        return queued;
      }
      state = state.copyWith(
        isSubmitting: false,
        error: dioErrorMessage(error, 'Could not save the $fuelType entry.'),
      );
      return false;
    } catch (e) {
      state =
          state.copyWith(isSubmitting: false, error: 'Unexpected error: $e');
      return false;
    }
  }
}
