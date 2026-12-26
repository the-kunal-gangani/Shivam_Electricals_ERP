import 'package:shivam_electricals/features/products/data/models/product.dart';

class CartLine {
  const CartLine({
    required this.product,
    required this.variant,
    this.qty = 1,
    this.customRate,
  });

  final Product product;
  final ProductVariant variant;
  final int qty;
  final double? customRate;

  CartLine copyWith({int? qty, double? customRate, bool clearRate = false}) {
    return CartLine(
      product: product,
      variant: variant,
      qty: qty ?? this.qty,
      customRate: clearRate ? null : (customRate ?? this.customRate),
    );
  }
}
