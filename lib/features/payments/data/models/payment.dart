class Payment {
  const Payment({
    required this.id,
    required this.receiptNo,
    required this.dealerId,
    required this.dealerName,
    required this.amount,
    required this.discount,
    required this.totalCredited,
    required this.mode,
    required this.status,
    required this.balanceAfter,
    required this.createdBy,
    this.dealerPhone,
    this.reference,
    this.note,
    this.receivedAt,
    this.voidedAt,
    this.voidReason,
  });

  final String id;
  final String receiptNo;
  final String dealerId;
  final String dealerName;
  final String? dealerPhone;
  final double amount;
  final double discount;
  final double totalCredited;
  final String mode;
  final String? reference;
  final String? note;
  final DateTime? receivedAt;
  final String status;
  final double balanceAfter;
  final String createdBy;
  final DateTime? voidedAt;
  final String? voidReason;

  bool get isVoid => status == 'void';

  String get modeLabel => switch (mode) {
    'cash' => 'Cash',
    'upi' => 'UPI',
    'bank' => 'Bank transfer',
    'cheque' => 'Cheque',
    _ => 'Other',
  };

  factory Payment.fromJson(Map<String, dynamic> json) {
    final dealer =
        json['dealer'] as Map<String, dynamic>? ?? const <String, dynamic>{};
    DateTime? date(String key) => DateTime.tryParse(json[key] as String? ?? '');
    return Payment(
      id: json['id'] as String,
      receiptNo: json['receiptNo'] as String,
      dealerId: json['dealerId'] as String,
      dealerName: dealer['name'] as String? ?? '',
      dealerPhone: dealer['phone'] as String?,
      amount: (json['amount'] as num).toDouble(),
      discount: (json['discount'] as num?)?.toDouble() ?? 0,
      totalCredited: (json['totalCredited'] as num?)?.toDouble() ?? 0,
      mode: json['mode'] as String,
      reference: json['reference'] as String?,
      note: json['note'] as String?,
      receivedAt: date('receivedAt'),
      status: json['status'] as String,
      balanceAfter: (json['balanceAfter'] as num?)?.toDouble() ?? 0,
      createdBy: json['createdBy'] as String,
      voidedAt: date('voidedAt'),
      voidReason: json['voidReason'] as String?,
    );
  }
}

class PaymentResult {
  const PaymentResult({
    required this.payment,
    required this.dealerBalance,
    required this.overpaid,
  });

  final Payment payment;
  final double dealerBalance;
  final bool overpaid;

  factory PaymentResult.fromJson(Map<String, dynamic> json) {
    return PaymentResult(
      payment: Payment.fromJson(json['payment'] as Map<String, dynamic>),
      dealerBalance: (json['dealerBalance'] as num?)?.toDouble() ?? 0,
      overpaid: json['overpaid'] == true,
    );
  }
}
