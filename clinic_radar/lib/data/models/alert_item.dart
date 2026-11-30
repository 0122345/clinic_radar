import '../../core/format.dart';

class AlertItem {
  const AlertItem({
    required this.id,
    required this.kind,
    required this.facilityId,
    required this.facilityName,
    required this.medicineId,
    required this.medicineLabel,
    required this.message,
    this.sentAt,
  });

  final int id;
  final String kind;
  final int facilityId;
  final String facilityName;
  final int medicineId;
  final String medicineLabel;
  final String message;
  final DateTime? sentAt;

  factory AlertItem.fromJson(Map<String, dynamic> json) => AlertItem(
        id: json['id'] as int,
        kind: json['kind'] as String,
        facilityId: json['facility'] as int,
        facilityName: json['facility_name'] as String,
        medicineId: json['medicine'] as int,
        medicineLabel: json['medicine_label'] as String,
        message: json['message'] as String,
        sentAt: parseDate(json['sent_at']),
      );

  String get title => switch (kind) {
        'out' => 'Out of stock',
        'expiry' => 'Expires before use',
        'transfer' => 'Transfer update',
        _ => 'Runs out before delivery',
      };
}
