import '../../core/format.dart';

class Batch {
  const Batch({
    required this.id,
    required this.medicineLabel,
    required this.batchNo,
    required this.quantity,
    required this.expiresOn,
    required this.daysToExpiry,
    this.willUse,
    this.atRisk = 0,
  });

  final int id;
  final String medicineLabel;
  final String batchNo;
  final int quantity;
  final DateTime expiresOn;
  final int daysToExpiry;
  final int? willUse;
  final int atRisk;

  factory Batch.fromJson(Map<String, dynamic> json) {
    final outlook = json['outlook'] as Map<String, dynamic>? ?? const {};
    return Batch(
      id: json['id'] as int,
      medicineLabel: json['medicine_label'] as String,
      batchNo: json['batch_no'] as String,
      quantity: json['quantity'] as int,
      expiresOn: parseDate(json['expires_on'])!,
      daysToExpiry: outlook['days_to_expiry'] as int? ?? 0,
      willUse: outlook['will_use'] as int?,
      atRisk: outlook['at_risk'] as int? ?? 0,
    );
  }

  bool get expiringSoon => daysToExpiry <= 60;
}
