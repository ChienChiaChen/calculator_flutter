import 'package:decimal/decimal.dart';
import 'package:intl/intl.dart';

/// Number formatter for display
class NumberFormatter {
  final NumberFormat _format = NumberFormat('#,##0.############', 'en_US');

  /// Format decimal for display
  String format(Decimal value) {
    // Convert to double for formatting
    final doubleValue = value.toDouble();

    // Handle very large or very small numbers with scientific notation
    if (doubleValue.abs() >= 1e12 || (doubleValue.abs() < 1e-6 && doubleValue != 0)) {
      return doubleValue.toStringAsExponential(2);
    }

    // Format with comma separators
    String result = _format.format(doubleValue);

    // Remove unnecessary trailing zeros after decimal point
    if (result.contains('.')) {
      result = result.replaceAll(RegExp(r'\.?0+$'), '');
    }

    return result;
  }
}
