import 'package:flutter/material.dart';
import 'package:shivam_electricals/core/theme/app_colors.dart';

class SplitBar extends StatelessWidget {
  const SplitBar({super.key, required this.first, required this.second});

  final double first;
  final double second;

  @override
  Widget build(BuildContext context) {
    final total = first + second;
    final firstFlex = total <= 0
        ? 1
        : (first / total * 1000).round().clamp(1, 999);
    final secondFlex = total <= 0
        ? 1
        : (second / total * 1000).round().clamp(1, 999);
    return ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: SizedBox(
        height: 10,
        child: total <= 0
            ? Container(color: AppColors.textSecondary.withValues(alpha: 0.25))
            : Row(
                children: [
                  Expanded(
                    flex: firstFlex,
                    child: Container(color: AppColors.primary),
                  ),
                  Expanded(
                    flex: secondFlex,
                    child: Container(color: Colors.orange.shade700),
                  ),
                ],
              ),
      ),
    );
  }
}
