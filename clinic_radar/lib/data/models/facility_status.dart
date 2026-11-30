import '../../core/format.dart';
import 'public_status.dart';

class FacilityStatus {
  const FacilityStatus({
    required this.facilityId,
    required this.facilityName,
    required this.medicineId,
    required this.medicineLabel,
    required this.status,
    this.phone = '',
    this.countedOn,
    this.distanceKm,
  });

  final int facilityId;
  final String facilityName;
  final int medicineId;
  final String medicineLabel;
  final PublicStatus status;
  final String phone;
  final DateTime? countedOn;
  final double? distanceKm;

  factory FacilityStatus.fromJson(Map<String, dynamic> json) => FacilityStatus(
        facilityId: json['facility'] as int,
        facilityName: json['facility_name'] as String,
        medicineId: json['medicine'] as int,
        medicineLabel: json['medicine_label'] as String,
        status: PublicStatus.parse(json['status'] as String?),
        phone: json['phone'] as String? ?? '',
        countedOn: parseDate(json['counted_on']),
        distanceKm: (json['distance_km'] as num?)?.toDouble(),
      );

  int get minutesAway => ((distanceKm ?? 0) * 6.5).round();
}

class FacilityDetail {
  const FacilityDetail({
    required this.id,
    required this.name,
    required this.medicines,
    this.phone = '',
    this.closesAt,
  });

  final int id;
  final String name;
  final String phone;
  final String? closesAt;
  final List<FacilityStatus> medicines;

  factory FacilityDetail.fromJson(Map<String, dynamic> json) => FacilityDetail(
        id: json['id'] as int,
        name: json['name'] as String,
        phone: json['phone'] as String? ?? '',
        closesAt: (json['closes_at'] as String?)?.substring(0, 5),
        medicines: (json['medicines'] as List)
            .map((row) => FacilityStatus.fromJson(row as Map<String, dynamic>))
            .toList(),
      );
}
