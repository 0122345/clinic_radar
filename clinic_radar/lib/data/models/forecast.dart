import '../../core/format.dart';

enum Risk { healthy, beforeDelivery, out }

class Forecast {
  const Forecast({
    required this.facilityId,
    required this.facilityName,
    required this.medicineId,
    required this.medicineLabel,
    required this.onHand,
    required this.risk,
    this.countedOn,
    this.dailyUse,
    this.daysLeft,
    this.lowDate,
    this.highDate,
    this.lowConfidence = false,
    this.enoughData = false,
  });

  final int facilityId;
  final String facilityName;
  final int medicineId;
  final String medicineLabel;
  final int onHand;
  final Risk risk;
  final DateTime? countedOn;
  final double? dailyUse;
  final double? daysLeft;
  final DateTime? lowDate;
  final DateTime? highDate;
  final bool lowConfidence;
  final bool enoughData;

  static Risk _risk(String? value) => switch (value) {
        'out' => Risk.out,
        'before_delivery' => Risk.beforeDelivery,
        _ => Risk.healthy,
      };

  factory Forecast.fromJson(Map<String, dynamic> json) => Forecast(
        facilityId: json['facility'] as int,
        facilityName: json['facility_name'] as String,
        medicineId: json['medicine'] as int,
        medicineLabel: json['medicine_label'] as String,
        onHand: json['on_hand'] as int,
        risk: _risk(json['risk'] as String?),
        countedOn: parseDate(json['counted_on']),
        dailyUse: (json['daily_use'] as num?)?.toDouble(),
        daysLeft: (json['days_left'] as num?)?.toDouble(),
        lowDate: parseDate(json['low_date']),
        highDate: parseDate(json['high_date']),
        lowConfidence: json['low_confidence'] as bool? ?? false,
        enoughData: json['enough_data'] as bool? ?? false,
      );

  int? get monthlyUse => dailyUse == null ? null : (dailyUse! * 30).round();
  int get days => onHand == 0 ? 0 : (daysLeft ?? 99).round();
}
