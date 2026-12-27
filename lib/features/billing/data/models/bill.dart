class BillDealer {
  const BillDealer({
    required this.name,
    this.phone,
    this.dealerType,
    this.gstin,
    this.address,
    this.city,
  });

  final String name;
  final String? phone;
  final String? dealerType;
  final String? gstin;
  final String? address;
  final String? city;

  factory BillDealer.fromJson(Map<String, dynamic> json) {
    return BillDealer(
      name: json['name'] as String? ?? '',
      phone: json['phone'] as String?,
      dealerType: json['dealerType'] as String?,
      gstin: json['gstin'] as String?,
      address: json['address'] as String?,
      city: json['city'] as String?,
    );
  }
}

class BillItem {
  const BillItem({
    required this.id,
    required this.productId,
    required this.variantId,
    required this.name,
    required this.unit,
    required this.qty,
    this.code,
    this.variantLabel,
    this.rate,
    this.amount,
    this.costRate,
  });

  final String id;
  final String productId;
  final String variantId;
  final String name;
  final String? code;
  final String? variantLabel;
  final String unit;
  final int qty;
  final double? rate;
  final double? amount;
  final double? costRate;

  factory BillItem.fromJson(Map<String, dynamic> json) {
    return BillItem(
      id: json['id'] as String,
      productId: json['productId'] as String,
      variantId: json['variantId'] as String,
      name: json['name'] as String,
      code: json['code'] as String?,
      variantLabel: json['variantLabel'] as String?,
      unit: json['unit'] as String? ?? 'pcs',
      qty: (json['qty'] as num).toInt(),
      rate: (json['rate'] as num?)?.toDouble(),
      amount: (json['amount'] as num?)?.toDouble(),
      costRate: (json['costRate'] as num?)?.toDouble(),
    );
  }
}

class Bill {
  const Bill({
    required this.id,
    required this.status,
    required this.billType,
    required this.dealerId,
    required this.dealer,
    required this.items,
    required this.createdBy,
    this.billNo,
    this.draftNo,
    this.total,
    this.note,
    this.createdAt,
    this.finalizedAt,
    this.cancelledAt,
    this.cancelReason,
  });

  final String id;
  final String? billNo;
  final String? draftNo;
  final String status;
  final String billType;
  final String dealerId;
  final BillDealer dealer;
  final List<BillItem> items;
  final double? total;
  final String? note;
  final String createdBy;
  final DateTime? createdAt;
  final DateTime? finalizedAt;
  final DateTime? cancelledAt;
  final String? cancelReason;

  String get number => billNo ?? draftNo ?? '-';
  bool get isDraft => status == 'draft';
  bool get isFinal => status == 'final';
  bool get isCancelled => status == 'cancelled';

  factory Bill.fromJson(Map<String, dynamic> json) {
    DateTime? date(String key) => DateTime.tryParse(json[key] as String? ?? '');
    return Bill(
      id: json['id'] as String,
      billNo: json['billNo'] as String?,
      draftNo: json['draftNo'] as String?,
      status: json['status'] as String,
      billType: json['billType'] as String,
      dealerId: json['dealerId'] as String,
      dealer: BillDealer.fromJson(json['dealer'] as Map<String, dynamic>),
      items: (json['items'] as List<dynamic>)
          .map((entry) => BillItem.fromJson(entry as Map<String, dynamic>))
          .toList(),
      total: (json['total'] as num?)?.toDouble(),
      note: json['note'] as String?,
      createdBy: json['createdBy'] as String,
      createdAt: date('createdAt'),
      finalizedAt: date('finalizedAt'),
      cancelledAt: date('cancelledAt'),
      cancelReason: json['cancelReason'] as String?,
    );
  }
}

class BillShop {
  const BillShop({
    required this.name,
    required this.address,
    required this.phone,
    required this.billTitle,
  });

  final String name;
  final String address;
  final String phone;
  final String billTitle;

  factory BillShop.fromJson(Map<String, dynamic> json) {
    return BillShop(
      name: json['name'] as String? ?? '',
      address: json['address'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      billTitle: json['billTitle'] as String? ?? 'Bill',
    );
  }
}

class StockWarning {
  const StockWarning({required this.name, required this.stockQty});

  final String name;
  final int stockQty;

  factory StockWarning.fromJson(Map<String, dynamic> json) {
    return StockWarning(
      name: json['name'] as String? ?? '',
      stockQty: (json['stockQty'] as num?)?.toInt() ?? 0,
    );
  }
}

class BillDetail {
  const BillDetail({required this.bill, this.shop});

  final Bill bill;
  final BillShop? shop;

  factory BillDetail.fromJson(Map<String, dynamic> json) {
    final shop = json['shop'];
    return BillDetail(
      bill: Bill.fromJson(json['bill'] as Map<String, dynamic>),
      shop: shop is Map<String, dynamic> ? BillShop.fromJson(shop) : null,
    );
  }
}

class CreateBillResult {
  const CreateBillResult({
    required this.bill,
    required this.warnings,
    required this.overLimit,
    required this.convertedToDraft,
  });

  final Bill bill;
  final List<StockWarning> warnings;
  final bool overLimit;
  final bool convertedToDraft;

  factory CreateBillResult.fromJson(Map<String, dynamic> json) {
    return CreateBillResult(
      bill: Bill.fromJson(json['bill'] as Map<String, dynamic>),
      warnings: (json['warnings'] as List<dynamic>? ?? const [])
          .map((entry) => StockWarning.fromJson(entry as Map<String, dynamic>))
          .toList(),
      overLimit: json['overLimit'] == true,
      convertedToDraft: json['convertedToDraft'] == true,
    );
  }
}

class BillSummary {
  const BillSummary({
    required this.id,
    required this.number,
    required this.status,
    required this.billType,
    required this.dealerName,
    required this.itemCount,
    required this.createdBy,
    this.total,
    this.createdAt,
    this.finalizedAt,
  });

  final String id;
  final String number;
  final String status;
  final String billType;
  final String dealerName;
  final int itemCount;
  final double? total;
  final String createdBy;
  final DateTime? createdAt;
  final DateTime? finalizedAt;

  factory BillSummary.fromJson(Map<String, dynamic> json) {
    DateTime? date(String key) => DateTime.tryParse(json[key] as String? ?? '');
    return BillSummary(
      id: json['id'] as String,
      number: json['number'] as String? ?? '-',
      status: json['status'] as String,
      billType: json['billType'] as String,
      dealerName: json['dealerName'] as String? ?? '',
      itemCount: (json['itemCount'] as num?)?.toInt() ?? 0,
      total: (json['total'] as num?)?.toDouble(),
      createdBy: json['createdBy'] as String,
      createdAt: date('createdAt'),
      finalizedAt: date('finalizedAt'),
    );
  }
}