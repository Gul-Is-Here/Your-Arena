import 'package:intl/intl.dart';

class CurrencyFormatter {
  CurrencyFormatter._();

  static final _fmt = NumberFormat('#,##0', 'en_US');

  static String format(double amount) => 'PKR ${_fmt.format(amount)}';

  static String formatInt(int amount) => 'PKR ${_fmt.format(amount)}';

  static String advanceLabel(double total) {
    final advance = total * 0.40;
    return 'PKR ${_fmt.format(advance)} (40% advance)';
  }

  /// Compact form: 1,200 → "PKR 1.2K", 1,500,000 → "PKR 1.5M"
  static String compact(double amount) {
    if (amount >= 1000000) {
      return 'PKR ${(amount / 1000000).toStringAsFixed(1)}M';
    } else if (amount >= 1000) {
      return 'PKR ${(amount / 1000).toStringAsFixed(1)}K';
    }
    return format(amount);
  }
}
