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