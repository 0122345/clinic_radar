import '../../core/format.dart';

Map<String, int> _risks(Object? raw) =>
    Map<String, int>.from(raw as Map? ?? const {});

class StaffHome {
  const StaffHome({
    required this.facility,
    required this.counted,
    required this.total,
    required this.risks,
    required this.expiring,
    this.nextDelivery,
    this.incomingTransfer,
  });

  final String facility;
  final int counted;
  final int total;
  final Map<String, int> risks;
  final List<String> expiring;
  final DateTime? nextDelivery;
  final int? incomingTransfer;

  factory StaffHome.fromJson(Map<String, dynamic> json) => StaffHome(
        facility: json['facility'] as String,
        counted: json['counted'] as int,
        total: json['total'] as int,
        risks: _risks(json['risks']),
        expiring: (json['expiring'] as List)
            .map((row) => (row as Map)['medicine'] as String)
            .toList(),
        nextDelivery: parseDate(json['next_delivery']),
        incomingTransfer: json['incoming_transfer'] as int?,
      );
}

class DistrictSummary {
  const DistrictSummary({
    required this.district,
    required this.risks,
    required this.facilities,
    required this.counted,
    required this.late,
    required this.transfersSuggested,
  });

  final String district;
  final Map<String, int> risks;
  final int facilities;
  final int counted;
  final List<String> late;
  final int transfersSuggested;

  factory DistrictSummary.fromJson(Map<String, dynamic> json) =>
      DistrictSummary(
        district: json['district'] as String,
        risks: _risks(json['risks']),
        facilities: json['facilities'] as int,
        counted: json['counted'] as int,
        late: List<String>.from(json['late'] as List),
        transfersSuggested: json['transfers_suggested'] as int,
      );
}

class CountStatus {
  const CountStatus({
    required this.name,
    required this.phone,
    required this.counted,
    required this.total,
    required this.status,
    this.lastSync,
  });

  final String name;
  final String phone;
  final int counted;
  final int total;
  final String status;
  final DateTime? lastSync;

  factory CountStatus.fromJson(Map<String, dynamic> json) => CountStatus(
        name: json['name'] as String,
        phone: json['phone'] as String? ?? '',
        counted: json['counted'] as int,
        total: json['total'] as int,
        status: json['status'] as String,
        lastSync: parseDate(json['last_sync']),
      );
}

class MonthlyReport {
  const MonthlyReport({
    required this.month,
    required this.facilities,
    required this.stockoutDays,
    required this.byMedicine,
    required this.transfersDone,
    this.onTimePercent,
    this.accuracyPercent,
  });

  final String month;
  final int facilities;
  final int stockoutDays;
  final List<(String, int)> byMedicine;
  final int transfersDone;
  final int? onTimePercent;
  final int? accuracyPercent;

  factory MonthlyReport.fromJson(Map<String, dynamic> json) => MonthlyReport(
        month: json['month'] as String,
        facilities: json['facilities'] as int,
        stockoutDays: json['stockout_days'] as int,
        byMedicine: (json['by_medicine'] as List)
            .map((row) => ((row as List)[0] as String, row[1] as int))
            .toList(),
        transfersDone: json['transfers_done'] as int,
        onTimePercent: json['on_time_percent'] as int?,
        accuracyPercent: json['forecast_accuracy_percent'] as int?,
      );
}
