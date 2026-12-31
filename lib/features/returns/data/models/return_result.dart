import 'package:shivam_electricals/features/billing/data/models/bill.dart';

class ReturnResult {
  const ReturnResult({
    required this.returnNo,
    required this.outcome,
    required this.total,
    required this.dealerBalance,
    required this.warnings,
  });

  final String returnNo;
  final String outcome;
  final double total;
  final double dealerBalance;
  final List<StockWarning> warnings;

  factory ReturnResult.fromJson(Map<String, dynamic> json) {
    final doc = json['return'] as Map<String, dynamic>;
    return ReturnResult(
      returnNo: doc['returnNo'] as String,
      outcome: doc['outcome'] as String,
      total: (doc['total'] as num?)?.toDouble() ?? 0,
      dealerBalance: (json['dealerBalance'] as num?)?.toDouble() ?? 0,
      warnings: (json['warnings'] as List<dynamic>? ?? const [])
          .map((entry) => StockWarning.fromJson(entry as Map<String, dynamic>))
          .toList(),
    );
  }
}
