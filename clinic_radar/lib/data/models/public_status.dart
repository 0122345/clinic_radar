enum PublicStatus {
  available,
  low,
  out,
  stale;

  static PublicStatus parse(String? value) => switch (value) {
        'available' => available,
        'low' => low,
        'out' => out,
        _ => stale,
      };

  String get key => switch (this) {
        available => 'available',
        low => 'low',
        out => 'out',
        stale => 'stale',
      };

  bool get findable => this == available || this == low;
}
