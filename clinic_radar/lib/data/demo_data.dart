abstract final class DemoData {
  static final _today = DateTime.now();
  static String _day(int offset) =>
      _today.add(Duration(days: offset)).toIso8601String().substring(0, 10);

  static const medicines = [
    {'id': 1, 'label': 'Amoxicillin 250 mg', 'form': 'Capsules', 'note': 'Antibiotic', 'centres': 4},
    {'id': 2, 'label': 'Amoxicillin 125 mg / 5 ml', 'form': 'Syrup', 'note': 'Syrup for children', 'centres': 1},
    {'id': 3, 'label': 'Coartem 20/120', 'form': 'Tablets', 'note': 'Antimalarial', 'centres': 3},
    {'id': 4, 'label': 'ORS + Zinc co-pack', 'form': 'Co-pack', 'note': 'Diarrhoea', 'centres': 5},
    {'id': 5, 'label': 'Metformin 500 mg', 'form': 'Tablets', 'note': 'Diabetes', 'centres': 2},
    {'id': 6, 'label': 'Paracetamol 500 mg', 'form': 'Tablets', 'note': 'Pain and fever', 'centres': 6},
    {'id': 7, 'label': 'Insulin 100 IU/ml', 'form': 'Vial', 'note': 'Diabetes', 'centres': 1},
  ];

  static const _centres = [
    (1, 'Kimironko Health Centre', 1.2, 'low'),
    (2, 'Remera Health Centre', 3.1, 'available'),
    (3, 'Kibagabaga Hospital', 4.6, 'available'),
    (4, 'Kacyiru Health Centre', 5.4, 'out'),
  ];

  static List<Map<String, dynamic>> availability(int medicineId) => [
        for (final (id, name, km, status) in _centres)
          {
            'facility': id,
            'facility_name': name,
            'medicine': medicineId,
            'medicine_label': medicines.firstWhere((m) => m['id'] == medicineId)['label'],
            'status': status,
            'phone': '+250788123456',
            'counted_on': _day(-2),
            'distance_km': km,
          },
      ];

  static Map<String, dynamic> facility(int id) {
    final centre = _centres.firstWhere((c) => c.$1 == id, orElse: () => _centres.first);
    const statuses = ['low', 'available', 'available', 'low', 'out', 'available', 'available'];
    return {
      'id': centre.$1,
      'name': centre.$2,
      'phone': '+250788123456',
      'closes_at': '17:00:00',
      'medicines': [
        for (var i = 0; i < medicines.length; i++)
          {
            'facility': centre.$1,
            'facility_name': centre.$2,
            'medicine': medicines[i]['id'],
            'medicine_label': medicines[i]['label'],
            'status': statuses[i],
            'counted_on': _day(-2),
          },
      ],
    };
  }

  static Map<String, dynamic> staffHome() => {
        'facility': 'Kimironko Health Centre',
        'next_delivery': _day(14),
        'counted': 4,
        'total': 7,
        'risks': {'healthy': 5, 'before_delivery': 1, 'out': 1},
        'expiring': [
          {'medicine': 'ORS + Zinc co-pack'},
          {'medicine': 'Paracetamol 500 mg'},
        ],
        'incoming_transfer': 1,
      };

  static List<Map<String, dynamic>> forecasts() {
    const names = ['Kimironko HC', 'Kacyiru HC', 'Gisozi HC', 'Jabana HC', 'Remera HC'];
    const days = [
      [8, 3, 45, 0, 26], [0, 12, 18, 6, 22], [15, 0, 9, 20, 5],
      [19, 25, 4, 40, 31], [63, 21, 30, 35, 40],
    ];
    return [
      for (var f = 0; f < names.length; f++)
        for (var m = 0; m < 5; m++)
          {
            'facility': f + 1,
            'facility_name': names[f],
            'medicine': m + 1,
            'medicine_label': medicines[m]['label'],
            'on_hand': days[f][m] * 15,
            'counted_on': _day(-2),
            'daily_use': 15.0,
            'days_left': days[f][m].toDouble(),
            'low_date': _day(days[f][m] - 2),
            'high_date': _day(days[f][m] + 3),
            'enough_data': true,
            'risk': days[f][m] == 0 ? 'out' : days[f][m] <= 10 ? 'before_delivery' : 'healthy',
          },
    ];
  }

  static List<Map<String, dynamic>> transfers() => [
        {
          'id': 1,
          'from_name': 'Remera Health Centre',
          'to_name': 'Kimironko Health Centre',
          'medicine_label': 'Amoxicillin 250 mg',
          'batch_no': 'A23-118',
          'batch_expiry': _day(80),
          'quantity': 400,
          'suggested_quantity': 400,
          'distance_km': 4.2,
          'status': 'proposed',
          'reasons': [
            'Kimironko runs out around ${_day(9)}, before its delivery',
            'Remera keeps at least 4 weeks of safety stock',
            'Within 4.2 km of each other',
            'Sends batch A23-118 expiring first',
          ],
        },
      ];

  static List<Map<String, dynamic>> batches() => [
        {
          'id': 1, 'medicine_label': 'ORS + Zinc co-pack', 'batch_no': 'OZ-2311',
          'quantity': 200, 'expires_on': _day(58),
          'outlook': {'days_to_expiry': 58, 'will_use': 90, 'at_risk': 110},
        },
        {
          'id': 2, 'medicine_label': 'Paracetamol 500 mg', 'batch_no': 'PC-0921',
          'quantity': 1000, 'expires_on': _day(87),
          'outlook': {'days_to_expiry': 87, 'will_use': 1000, 'at_risk': 0},
        },
      ];
}
