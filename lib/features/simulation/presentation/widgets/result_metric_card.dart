import 'package:flutter/material.dart';

class ResultMetricCard extends StatelessWidget {
  const ResultMetricCard({
    super.key,
    required this.label,
    required this.value,
    this.subtitle,
    this.icon,
    this.alignment = CrossAxisAlignment.start,
    this.isPrimary = false,
  });

  final String label;
  final String value;
  final String? subtitle;
  final IconData? icon;
  final CrossAxisAlignment alignment;
  final bool isPrimary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final backgroundColor = isPrimary ? Colors.black : Colors.white;
    final foregroundColor = isPrimary ? Colors.white : Colors.black;
    final borderColor = isPrimary ? Colors.black : Colors.black12;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: alignment,
        children: [
          Row(
            children: [
              if (icon != null) ...[
                Icon(icon, size: 18, color: foregroundColor),
                const SizedBox(width: 8),
              ],
              Expanded(
                child: Text(
                  label,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: foregroundColor.withValues(alpha: 0.72),
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.2,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: theme.textTheme.headlineSmall?.copyWith(
              color: foregroundColor,
              fontWeight: FontWeight.w800,
              height: 1.1,
            ),
          ),
          if (subtitle != null && subtitle!.trim().isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              subtitle!,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: foregroundColor.withValues(alpha: 0.72),
                height: 1.35,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
