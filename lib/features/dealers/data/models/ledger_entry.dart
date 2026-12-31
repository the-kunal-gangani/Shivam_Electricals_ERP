class LedgerEntry {
  const LedgerEntry({
    required this.id,
    required this.type,
    required this.amount,
    required this.balanceAfter,
    this.note,
    this.createdAt,
  });

  final String id;
  final String type;
  final double amount;
  final double balanceAfter;
  final String? note;
  final DateTime? createdAt;

  String get label => switch (type) {
    'opening' => 'Opening balance',
    'adjustment' => 'Adjustment',
    'bill' => 'Bill',
    'bill_cancel' => 'Bill cancelled',
    'payment' => 'Payment received',
    'discount' => 'Discount',
    'payment_void' => 'Payment voided',
    'discount_void' => 'Discount voided',
    'return_credit' => 'Return credit',
    _ => type,
  };

  factory LedgerEntry.fromJson(Map<String, dynamic> json) {
    return LedgerEntry(
      id: json['id'] as String,
      type: json['type'] as String,
      amount: (json['amount'] as num).toDouble(),
      balanceAfter: (json['balanceAfter'] as num).toDouble(),
      note: json['note'] as String?,
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? ''),
    );
  }
}
