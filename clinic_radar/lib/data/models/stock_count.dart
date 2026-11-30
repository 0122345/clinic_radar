import 'dart:math';

class StockCount {
  StockCount({
    required this.medicineId,
    required this.countedOn,
    required this.onHand,
    this.received = 0,
    this.lost = 0,
    this.note = '',
    this.confirmed = false,
    String? clientId,
  }) : clientId = clientId ?? _uuid();

  final String clientId;
  final int medicineId;
  final DateTime countedOn;
  final int onHand;
  final int received;
  final int lost;
  final String note;
  final bool confirmed;

  static String _uuid() {
    final rnd = Random.secure();
    final bytes = List<int>.generate(16, (_) => rnd.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
        '${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
  }

  StockCount copyWith({bool? confirmed, String? note}) => StockCount(
        clientId: clientId,
        medicineId: medicineId,
        countedOn: countedOn,
        onHand: onHand,
        received: received,
        lost: lost,
        note: note ?? this.note,
        confirmed: confirmed ?? this.confirmed,
      );

  Map<String, dynamic> toJson() => {
        'client_id': clientId,
        'medicine': medicineId,
        'counted_on': countedOn.toIso8601String().substring(0, 10),
        'on_hand': onHand,
        'received': received,
        'lost': lost,
        'note': note,
        'confirmed': confirmed,
      };

  factory StockCount.fromJson(Map<String, dynamic> json) => StockCount(
        clientId: json['client_id'] as String,
        medicineId: json['medicine'] as int,
        countedOn: DateTime.parse(json['counted_on'] as String),
        onHand: json['on_hand'] as int,
        received: json['received'] as int? ?? 0,
        lost: json['lost'] as int? ?? 0,
        note: json['note'] as String? ?? '',
        confirmed: json['confirmed'] as bool? ?? false,
      );
}
