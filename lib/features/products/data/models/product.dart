class ProductVariant {
  const ProductVariant({
    required this.id,
    required this.label,
    required this.isActive,
    required this.stockQty,
    required this.reorderLevel,
    required this.lowStock,
    required this.rateSet,
    this.wholesaleRate,
    this.retailRate,
    this.mrp,
    this.costRate,
    this.dealerPrice,
  });

  final String id;
  final String label;
  final bool isActive;
  final int stockQty;
  final int reorderLevel;
  final bool lowStock;
  final bool rateSet;
  final double? wholesaleRate;
  final double? retailRate;
  final double? mrp;
  final double? costRate;
  final double? dealerPrice;

  factory ProductVariant.fromJson(Map<String, dynamic> json) {
    double? number(String key) => (json[key] as num?)?.toDouble();
    return ProductVariant(
      id: json['id'] as String,
      label: json['label'] as String,
      isActive: json['isActive'] as bool? ?? true,
      stockQty: (json['stockQty'] as num?)?.toInt() ?? 0,
      reorderLevel: (json['reorderLevel'] as num?)?.toInt() ?? 0,
      lowStock: json['lowStock'] as bool? ?? false,
      rateSet: json['rateSet'] as bool? ?? false,
      wholesaleRate: number('wholesaleRate'),
      retailRate: number('retailRate'),
      mrp: number('mrp'),
      costRate: number('costRate'),
      dealerPrice: number('dealerPrice'),
    );
  }
}

class Product {
  const Product({
    required this.id,
    required this.brand,
    required this.category,
    required this.name,
    required this.unit,
    required this.packSize,
    required this.isActive,
    required this.needsReview,
    required this.variants,
    this.series,
    this.code,
  });

  final String id;
  final String brand;
  final String? series;
  final String category;
  final String name;
  final String? code;
  final String unit;
  final int packSize;
  final bool isActive;
  final bool needsReview;
  final List<ProductVariant> variants;

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] as String,
      brand: json['brand'] as String,
      series: json['series'] as String?,
      category: json['category'] as String,
      name: json['name'] as String,
      code: json['code'] as String?,
      unit: json['unit'] as String? ?? 'pcs',
      packSize: (json['packSize'] as num?)?.toInt() ?? 1,
      isActive: json['isActive'] as bool? ?? true,
      needsReview: json['needsReview'] as bool? ?? false,
      variants: (json['variants'] as List<dynamic>)
          .map((entry) => ProductVariant.fromJson(entry as Map<String, dynamic>))
          .toList(),
    );
  }
}