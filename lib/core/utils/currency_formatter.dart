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
}
