import 'package:flutter/foundation.dart';

/// Utility helpers for formatting amounts in a compact, readable way
/// for the monochrome UV planner UI.
///
/// The formatter intentionally stays dependency-free so it can be used
/// in domain-adjacent presentation code without pulling in extra packages.
@immutable
final class AmountFormatter {
  const AmountFormatter._();

  /// Formats an integer amount with spaces as thousands separators.
  ///
  /// Example:
  /// - 0 -> `0`
  /// - 10000 -> `10 000`
  /// - 1250000 -> `1 250 000`
  static String formatInt(int value) {
    final isNegative = value < 0;
    final digits = value.abs().toString();
    final buffer = StringBuffer();

    for (var i = 0; i < digits.length; i++) {
      final reverseIndex = digits.length - i;
      buffer.write(digits[i]);

      if (reverseIndex > 1 && reverseIndex % 3 == 1) {
        buffer.write(' ');
      }
    }

    final formatted = buffer.toString();
    return isNegative ? '-$formatted' : formatted;
  }

  /// Formats an amount and appends the unit label.
  ///
  /// Example:
  /// - `formatCurrency(500000, unit: 'UV')` -> `500 000 UV`
  /// - `formatCurrency(1450, unit: 'FCFA')` -> `1 450 FCFA`
  static String formatCurrency(int value, {String unit = 'UV'}) {
    final normalizedUnit = unit.trim();
    final formatted = formatInt(value);

    if (normalizedUnit.isEmpty) {
      return formatted;
    }

    return '$formatted $normalizedUnit';
  }

  /// Returns a short label useful for cards and metrics.
  ///
  /// Example:
  /// - `commissionLabel(2250)` -> `Commission: 2 250`
  /// - `commissionLabel(2250, unit: 'FCFA')` -> `Commission: 2 250 FCFA`
  static String commissionLabel(
    int value, {
    String unit = '',
    String prefix = 'Commission',
  }) {
    final formattedValue = unit.trim().isEmpty
        ? formatInt(value)
        : formatCurrency(value, unit: unit);

    return '$prefix: $formattedValue';
  }

  /// Formats a range such as tier boundaries.
  ///
  /// Example:
  /// - `formatRange(10000, 99995)` -> `10 000 - 99 995`
  /// - `formatRange(20000000, null, unit: 'FCFA')` -> `20 000 000 FCFA+`
  static String formatRange(int lower, int? upper, {String unit = ''}) {
    final normalizedUnit = unit.trim();

    if (upper == null) {
      final lowerText = normalizedUnit.isEmpty
          ? formatInt(lower)
          : formatCurrency(lower, unit: normalizedUnit);
      return '$lowerText+';
    }

    final lowerText = formatInt(lower);
    final upperText = formatInt(upper);

    if (normalizedUnit.isEmpty) {
      return '$lowerText - $upperText';
    }

    return '$lowerText - $upperText $normalizedUnit';
  }

  /// Formats a lightweight ratio/summary text.
  ///
  /// Example:
  /// - `formatUsage(350000, 500000)` -> `350 000 / 500 000`
  static String formatUsage(int used, int total, {String unit = ''}) {
    final normalizedUnit = unit.trim();

    if (normalizedUnit.isEmpty) {
      return '${formatInt(used)} / ${formatInt(total)}';
    }

    return '${formatCurrency(used, unit: normalizedUnit)} / ${formatCurrency(total, unit: normalizedUnit)}';
  }
}
