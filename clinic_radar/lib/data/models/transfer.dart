import '../../core/format.dart';

class Transfer {
  const Transfer({
    required this.id,
    required this.fromName,
    required this.toName,
    required this.medicineLabel,
    required this.quantity,
    required this.suggested,
    required this.distanceKm,
    required this.reasons,
    required this.status,
    this.batchNo,
    this.batchExpiry,
    this.decidedAt,
  });

  final int id;
  final String fromName;
  final String toName;
  final String medicineLabel;
  final int quantity;
  final int suggested;
  final double distanceKm;
  final List<String> reasons;
  final String status;
  final String? batchNo;
  final DateTime? batchExpiry;
  final DateTime? decidedAt;

  factory Transfer.fromJson(Map<String, dynamic> json) => Transfer(
        id: json['id'] as int,
        fromName: json['from_name'] as String,
        toName: json['to_name'] as String,
        medicineLabel: json['medicine_label'] as String,
        quantity: json['quantity'] as int,
        suggested: json['suggested_quantity'] as int,
        distanceKm: (json['distance_km'] as num).toDouble(),
        reasons: List<String>.from(json['reasons'] as List),
        status: json['status'] as String,
        batchNo: json['batch_no'] as String?,
        batchExpiry: parseDate(json['batch_expiry']),
        decidedAt: parseDate(json['decided_at']),
      );

  int get minutes => (distanceKm * 3.6).round();
}
