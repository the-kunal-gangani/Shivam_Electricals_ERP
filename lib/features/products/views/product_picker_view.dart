import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shivam_electricals/core/theme/app_colors.dart';
import 'package:shivam_electricals/core/utils/money.dart';
import 'package:shivam_electricals/core/widgets/state_view.dart';
import 'package:shivam_electricals/core/widgets/app_ui.dart';
import 'package:shivam_electricals/features/products/controllers/product_picker_controller.dart';
import 'package:shivam_electricals/features/products/data/models/product.dart';

class ProductPickerView extends GetView<ProductPickerController> {
  const ProductPickerView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          autofocus: true,
          onChanged: (value) => controller.query.value = value,
          style: const TextStyle(color: Colors.white),
          cursorColor: Colors.white,
          decoration: const InputDecoration(
            hintText: 'Search item, brand or code',
            hintStyle: TextStyle(color: Colors.white70),
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            filled: false,
          ),
        ),
      ),
      body: AppBackground(
        child: StateView(
          controller: controller,
          onRetry: controller.reload,
          emptyMessage: 'No items found.',
          builder: () => ListView.builder(
            controller: controller.scroll,
            padding: const EdgeInsets.all(12),
            itemCount: controller.items.length + 1,
            itemBuilder: (context, index) {
              if (index == controller.items.length) {
                return Obx(
                  () => controller.loadingMore.value
                      ? const Padding(
                          padding: EdgeInsets.all(16),
                          child: Center(child: CircularProgressIndicator()),
                        )
                      : const SizedBox(height: 24),
                );
              }
              return _ProductCard(
                product: controller.items[index],
                controller: controller,
              );
            },
          ),
        ),
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({required this.product, required this.controller});

  final Product product;
  final ProductPickerController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final subtitle = [
      product.brand,
      if (product.code != null) product.code!,
    ].join('  ·  ');

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(product.name, style: theme.textTheme.titleMedium),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            for (final variant in product.variants.where(
              (entry) => entry.isActive,
            ))
              _VariantRow(
                product: product,
                variant: variant,
                controller: controller,
              ),
          ],
        ),
      ),
    );
  }
}

class _VariantRow extends StatelessWidget {
  const _VariantRow({
    required this.product,
    required this.variant,
    required this.controller,
  });

  final Product product;
  final ProductVariant variant;
  final ProductPickerController controller;

  @override
  Widget build(BuildContext context) {
    final selectable = controller.isSelectable(variant);
    final stockColor = variant.stockQty <= 0
        ? AppColors.error
        : (variant.lowStock ? Colors.orange.shade800 : AppColors.textSecondary);

    return ListTile(
      dense: true,
      enabled: selectable,
      onTap: selectable ? () => controller.select(product, variant) : null,
      title: Text(variant.label),
      subtitle: Text(
        'Stock: ${variant.stockQty}',
        style: TextStyle(color: stockColor),
      ),
      trailing: Text(
        variant.rateSet ? formatRupees(variant.wholesaleRate) : 'No rate',
        style: Theme.of(context).textTheme.titleSmall,
      ),
    );
  }
}
