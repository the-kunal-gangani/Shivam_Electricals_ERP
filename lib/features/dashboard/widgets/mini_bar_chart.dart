import 'package:flutter/material.dart';
import 'package:shivam_electricals/core/theme/app_colors.dart';
import 'package:shivam_electricals/core/utils/money.dart';

class MiniBarChart extends StatelessWidget {
  const MiniBarChart({
    super.key,
    required this.values,
    required this.labels,
    this.barHeight = 110,
  });

  final List<double> values;
  final List<String> labels;
  final double barHeight;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    var maxValue = 0.0;
    for (final value in values) {
      if (value > maxValue) maxValue = value;
    }

    return SizedBox(
      height: barHeight + 44,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var index = 0; index < values.length; index++)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      values[index] > 0 ? compactRupees(values[index]) : '',
                      style: theme.textTheme.labelSmall?.copyWith(fontSize: 9),
                      maxLines: 1,
                    ),
                    const SizedBox(height: 2),
                    Container(
                      height: maxValue == 0
                          ? 2
                          : (barHeight * values[index] / maxValue).clamp(
                              2.0,
                              barHeight,
                            ),
                      decoration: BoxDecoration(
                        color: values[index] > 0
                            ? AppColors.primary
                            : AppColors.textSecondary.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      labels[index],
                      style: theme.textTheme.labelSmall?.copyWith(fontSize: 10),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
