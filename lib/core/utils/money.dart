String formatRupees(num? value, {bool symbol = true}) {
  if (value == null) return '-';
  final negative = value < 0 && value.abs() >= 0.005;
  final parts = value.abs().toStringAsFixed(2).split('.');
  final decimals = parts[1] == '00' ? '' : '.${parts[1]}';
  final sign = negative ? '-' : '';
  final mark = symbol ? '₹' : '';
  return '$sign$mark${_groupIndian(parts[0])}$decimals';
}

String _groupIndian(String digits) {
  if (digits.length <= 3) return digits;
  final lastThree = digits.substring(digits.length - 3);
  var rest = digits.substring(0, digits.length - 3);
  final groups = <String>[];
  while (rest.length > 2) {
    groups.insert(0, rest.substring(rest.length - 2));
    rest = rest.substring(0, rest.length - 2);
  }
  if (rest.isNotEmpty) groups.insert(0, rest);
  return '${groups.join(',')},$lastThree';
}

String compactRupees(num value) {
  final absolute = value.abs();
  final sign = value < 0 ? '-' : '';
  String trim(double number) {
    final text = number.toStringAsFixed(1);
    return text.endsWith('.0') ? text.substring(0, text.length - 2) : text;
  }

  if (absolute >= 10000000) return '$sign₹${trim(absolute / 10000000)}Cr';
  if (absolute >= 100000) return '$sign₹${trim(absolute / 100000)}L';
  if (absolute >= 1000) return '$sign₹${trim(absolute / 1000)}k';
  return '$sign₹${absolute.round()}';
}
