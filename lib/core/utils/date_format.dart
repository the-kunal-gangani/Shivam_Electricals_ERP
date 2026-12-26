String formatDateTime(DateTime? value) {
  if (value == null) return '-';
  final local = value.toLocal();
  final hour12 = local.hour % 12 == 0 ? 12 : local.hour % 12;
  final suffix = local.hour >= 12 ? 'pm' : 'am';
  String two(int number) => number.toString().padLeft(2, '0');
  return '${two(local.day)}/${two(local.month)}/${local.year}  $hour12:${two(local.minute)} $suffix';
}
