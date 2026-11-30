enum StaffRole { storeManager, pharmacist, healthOfficer, admin }

class StaffUser {
  const StaffUser({
    required this.id,
    required this.name,
    required this.phone,
    required this.role,
    this.district = '',
    this.facilityName,
  });

  final int id;
  final String name;
  final String phone;
  final StaffRole role;
  final String district;
  final String? facilityName;

  static StaffRole _role(String? value) => switch (value) {
        'pharmacist' => StaffRole.pharmacist,
        'health_officer' => StaffRole.healthOfficer,
        'admin' => StaffRole.admin,
        _ => StaffRole.storeManager,
      };

  factory StaffUser.fromJson(Map<String, dynamic> json) => StaffUser(
        id: json['id'] as int,
        name: json['name'] as String? ?? '',
        phone: json['phone'] as String,
        role: _role(json['role'] as String?),
        district: json['district'] as String? ?? '',
        facilityName: json['facility_name'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'phone': phone,
        'role': switch (role) {
          StaffRole.pharmacist => 'pharmacist',
          StaffRole.healthOfficer => 'health_officer',
          StaffRole.admin => 'admin',
          StaffRole.storeManager => 'store_manager',
        },
        'district': district,
        'facility_name': facilityName,
      };

  bool get isDistrict => role != StaffRole.storeManager;
  String get firstName => name.split(' ').first;
}
