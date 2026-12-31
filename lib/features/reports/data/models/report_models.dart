double _d(Object? value) => (value as num?)?.toDouble() ?? 0;
int _i(Object? value) => (value as num?)?.toInt() ?? 0;

class SalesSplit {
  const SalesSplit({required this.count, required this.total});

  final int count;
  final double total;

  factory SalesSplit.fromJson(Map<String, dynamic> json) =>
      SalesSplit(count: _i(json['count']), total: _d(json['total']));
}

class SalesFigures {
  const SalesFigures({
    required this.total,
    required this.count,
    required this.averageBill,
    required this.wholesale,
    required this.retail,
  });

  final double total;
  final int count;
  final double averageBill;
  final SalesSplit wholesale;
  final SalesSplit retail;

  factory SalesFigures.fromJson(Map<String, dynamic> json) {
    return SalesFigures(
      total: _d(json['total']),
      count: _i(json['count']),
      averageBill: _d(json['averageBill']),
      wholesale: SalesSplit.fromJson(json['wholesale'] as Map<String, dynamic>),
      retail: SalesSplit.fromJson(json['retail'] as Map<String, dynamic>),
    );
  }
}

class ReturnFigures {
  const ReturnFigures({
    required this.creditTotal,
    required this.refundTotal,
    required this.replacements,
  });

  final double creditTotal;
  final double refundTotal;
  final int replacements;

  factory ReturnFigures.fromJson(Map<String, dynamic> json) {
    return ReturnFigures(
      creditTotal: _d(json['creditTotal']),
      refundTotal: _d(json['refundTotal']),
      replacements: _i(json['replacements']),
    );
  }
}

class CollectionFigures {
  const CollectionFigures({
    required this.received,
    required this.discountGiven,
    required this.count,
  });

  final double received;
  final double discountGiven;
  final int count;

  factory CollectionFigures.fromJson(Map<String, dynamic> json) {
    return CollectionFigures(
      received: _d(json['received']),
      discountGiven: _d(json['discountGiven']),
      count: _i(json['count']),
    );
  }
}

class ProfitFigures {
  const ProfitFigures({
    required this.revenue,
    required this.revenueWithCost,
    required this.cost,
    required this.profit,
    this.coveragePercent,
  });

  final double revenue;
  final double revenueWithCost;
  final double cost;
  final double profit;
  final double? coveragePercent;

  factory ProfitFigures.fromJson(Map<String, dynamic> json) {
    return ProfitFigures(
      revenue: _d(json['revenue']),
      revenueWithCost: _d(json['revenueWithCost']),
      cost: _d(json['cost']),
      profit: _d(json['profit']),
      coveragePercent: (json['coveragePercent'] as num?)?.toDouble(),
    );
  }
}

class OutstandingFigures {
  const OutstandingFigures({
    required this.receivable,
    required this.advances,
    required this.dealersOwing,
    required this.overLimitDealers,
  });

  final double receivable;
  final double advances;
  final int dealersOwing;
  final int overLimitDealers;

  factory OutstandingFigures.fromJson(Map<String, dynamic> json) {
    return OutstandingFigures(
      receivable: _d(json['receivable']),
      advances: _d(json['advances']),
      dealersOwing: _i(json['dealersOwing']),
      overLimitDealers: _i(json['overLimitDealers']),
    );
  }
}

class StockFigures {
  const StockFigures({
    required this.items,
    required this.pieces,
    required this.outOfStock,
    required this.negative,
    required this.valueAtCost,
    required this.itemsValued,
    required this.lowStockItems,
  });

  final int items;
  final int pieces;
  final int outOfStock;
  final int negative;
  final double valueAtCost;
  final int itemsValued;
  final int lowStockItems;

  factory StockFigures.fromJson(Map<String, dynamic> json) {
    return StockFigures(
      items: _i(json['items']),
      pieces: _i(json['pieces']),
      outOfStock: _i(json['outOfStock']),
      negative: _i(json['negative']),
      valueAtCost: _d(json['valueAtCost']),
      itemsValued: _i(json['itemsValued']),
      lowStockItems: _i(json['lowStockItems']),
    );
  }
}

class SummaryReport {
  const SummaryReport({
    required this.sales,
    required this.returns,
    required this.netSales,
    required this.collections,
    required this.profit,
    required this.outstanding,
    required this.stock,
  });

  final SalesFigures sales;
  final ReturnFigures returns;
  final double netSales;
  final CollectionFigures collections;
  final ProfitFigures profit;
  final OutstandingFigures outstanding;
  final StockFigures stock;

  factory SummaryReport.fromJson(Map<String, dynamic> json) {
    return SummaryReport(
      sales: SalesFigures.fromJson(json['sales'] as Map<String, dynamic>),
      returns: ReturnFigures.fromJson(json['returns'] as Map<String, dynamic>),
      netSales: _d(json['netSales']),
      collections: CollectionFigures.fromJson(
        json['collections'] as Map<String, dynamic>,
      ),
      profit: ProfitFigures.fromJson(json['profit'] as Map<String, dynamic>),
      outstanding: OutstandingFigures.fromJson(
        json['outstanding'] as Map<String, dynamic>,
      ),
      stock: StockFigures.fromJson(json['stock'] as Map<String, dynamic>),
    );
  }
}

class DailySale {
  const DailySale({
    required this.date,
    required this.bills,
    required this.total,
    required this.wholesale,
    required this.retail,
  });

  final String date;
  final int bills;
  final double total;
  final double wholesale;
  final double retail;

  factory DailySale.fromJson(Map<String, dynamic> json) {
    return DailySale(
      date: json['date'] as String,
      bills: _i(json['bills']),
      total: _d(json['total']),
      wholesale: _d(json['wholesale']),
      retail: _d(json['retail']),
    );
  }
}

class TopDealer {
  const TopDealer({
    required this.dealerId,
    required this.name,
    required this.bills,
    required this.total,
    required this.outstanding,
  });

  final String dealerId;
  final String name;
  final int bills;
  final double total;
  final double outstanding;

  factory TopDealer.fromJson(Map<String, dynamic> json) {
    return TopDealer(
      dealerId: json['dealerId'] as String,
      name: json['name'] as String? ?? '',
      bills: _i(json['bills']),
      total: _d(json['total']),
      outstanding: _d(json['outstanding']),
    );
  }
}

class StaffSale {
  const StaffSale({
    required this.userId,
    required this.name,
    required this.bills,
    required this.total,
    this.role,
  });

  final String userId;
  final String name;
  final String? role;
  final int bills;
  final double total;

  factory StaffSale.fromJson(Map<String, dynamic> json) {
    return StaffSale(
      userId: json['userId'] as String,
      name: json['name'] as String? ?? 'Unknown',
      role: json['role'] as String?,
      bills: _i(json['bills']),
      total: _d(json['total']),
    );
  }
}

class OutstandingDealer {
  const OutstandingDealer({
    required this.dealerId,
    required this.name,
    required this.dealerTypeLabel,
    required this.balance,
    required this.creditLimit,
    required this.overLimit,
    this.phone,
  });

  final String dealerId;
  final String name;
  final String? phone;
  final String dealerTypeLabel;
  final double balance;
  final double creditLimit;
  final bool overLimit;

  factory OutstandingDealer.fromJson(Map<String, dynamic> json) {
    return OutstandingDealer(
      dealerId: json['dealerId'] as String,
      name: json['name'] as String? ?? '',
      phone: json['phone'] as String?,
      dealerTypeLabel: json['dealerTypeLabel'] as String? ?? '',
      balance: _d(json['balance']),
      creditLimit: _d(json['creditLimit']),
      overLimit: json['overLimit'] == true,
    );
  }
}

class LowStockItem {
  const LowStockItem({
    required this.productId,
    required this.variantId,
    required this.brand,
    required this.name,
    required this.label,
    required this.stockQty,
    required this.reorderLevel,
    required this.shortBy,
    this.code,
  });

  final String productId;
  final String variantId;
  final String brand;
  final String name;
  final String? code;
  final String label;
  final int stockQty;
  final int reorderLevel;
  final int shortBy;

  factory LowStockItem.fromJson(Map<String, dynamic> json) {
    return LowStockItem(
      productId: json['productId'] as String,
      variantId: json['variantId'] as String,
      brand: json['brand'] as String? ?? '',
      name: json['name'] as String? ?? '',
      code: json['code'] as String?,
      label: json['label'] as String? ?? '',
      stockQty: _i(json['stockQty']),
      reorderLevel: _i(json['reorderLevel']),
      shortBy: _i(json['shortBy']),
    );
  }
}

class MySummary {
  const MySummary({
    required this.todayBills,
    required this.todayTotal,
    required this.monthBills,
    required this.monthTotal,
    required this.draftsPending,
    required this.lowStockItems,
  });

  final int todayBills;
  final double todayTotal;
  final int monthBills;
  final double monthTotal;
  final int draftsPending;
  final int lowStockItems;

  factory MySummary.fromJson(Map<String, dynamic> json) {
    final today =
        json['today'] as Map<String, dynamic>? ?? const <String, dynamic>{};
    final month =
        json['month'] as Map<String, dynamic>? ?? const <String, dynamic>{};
    return MySummary(
      todayBills: _i(today['bills']),
      todayTotal: _d(today['total']),
      monthBills: _i(month['bills']),
      monthTotal: _d(month['total']),
      draftsPending: _i(json['draftsPending']),
      lowStockItems: _i(json['lowStockItems']),
    );
  }
}
