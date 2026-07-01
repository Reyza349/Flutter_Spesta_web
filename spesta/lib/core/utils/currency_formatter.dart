import 'package:intl/intl.dart';

/// Utility untuk format angka ke format Rupiah.
class CurrencyFormatter {
  CurrencyFormatter._();

  static final _fullFormat = NumberFormat('#,###', 'id_ID');

  /// Format penuh: Rp240.000
  static String format(double amount) {
    return 'Rp${_fullFormat.format(amount.round())}';
  }

  /// Format ringkas: Rp1,24jt / Rp187rb / Rp64rb
  static String formatShort(double amount) {
    final abs = amount.abs();
    final prefix = amount < 0 ? '−' : (amount > 0 ? '+' : '');

    if (abs >= 1000000) {
      final jt = abs / 1000000;
      return '${prefix}Rp${jt.toStringAsFixed(2).replaceAll('.', ',')}jt';
    } else if (abs >= 1000) {
      final rb = (abs / 1000).round();
      return '${prefix}Rp${rb}rb';
    } else {
      return '${prefix}Rp${abs.round()}';
    }
  }

  /// Format dengan tanda +/- untuk balance
  static String formatBalance(double amount) {
    if (amount.abs() < 0.01) return 'Rp0';
    return formatShort(amount);
  }

  /// Format tanggal: "3 Jul"
  static String formatDate(DateTime date) {
    return DateFormat('d MMM', 'id_ID').format(date);
  }
}
