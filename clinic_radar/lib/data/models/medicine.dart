class Medicine {
  const Medicine({
    required this.id,
    required this.label,
    this.form = '',
    this.note = '',
    this.hospitalOnly = false,
    this.centres = 0,
  });

  final int id;
  final String label;
  final String form;
  final String note;
  final bool hospitalOnly;
  final int centres;

  factory Medicine.fromJson(Map<String, dynamic> json) => Medicine(
        id: json['id'] as int,
        label: json['label'] as String,
        form: json['form'] as String? ?? '',
        note: json['note'] as String? ?? '',
        hospitalOnly: json['hospital_only'] as bool? ?? false,
        centres: json['centres'] as int? ?? 0,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'label': label,
        'form': form,
        'note': note,
        'hospital_only': hospitalOnly,
        'centres': centres,
      };

  String get subtitle => [form, note].where((s) => s.isNotEmpty).join(' · ');
}
