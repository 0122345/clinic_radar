const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

String shortDate(DateTime? date) =>
    date == null ? '—' : '${date.day} ${_months[date.month - 1]}';

String monthYear(DateTime date) => '${_months[date.month - 1]} ${date.year}';

String monthName(DateTime date) => _months[date.month - 1];

DateTime? parseDate(Object? value) =>
    value is String ? DateTime.tryParse(value) : null;

String grouped(num value) => value.round().toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (_) => ',',
    );

String ago(DateTime? time) {
  if (time == null) return 'never';
  final diff = DateTime.now().difference(time);
  if (diff.inDays >= 2) return '${diff.inDays} days ago';
  if (diff.inDays == 1) return 'yesterday';
  if (diff.inHours >= 1) return '${diff.inHours} h ago';
  return 'today';
}
