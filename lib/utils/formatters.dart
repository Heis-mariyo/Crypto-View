/// Formatting helpers for prices, compact market numbers, percentages, and dates.
class CryptoFormatters {
  CryptoFormatters._();

  static String formatPrice(double value) {
    if (value == 0) return '\$0.00';
    final abs = value.abs();
    if (abs >= 1000) {
      return '\$${_withCommas(value, 2)}';
    }
    if (abs >= 1) {
      return '\$${value.toStringAsFixed(2)}';
    }
    if (abs >= 0.01) {
      return '\$${value.toStringAsFixed(4)}';
    }
    return '\$${value.toStringAsFixed(6)}';
  }

  static String formatCompactUsd(double value) {
    if (value <= 0) return '--';
    if (value >= 1e12) return '\$${(value / 1e12).toStringAsFixed(2)}T';
    if (value >= 1e9) return '\$${(value / 1e9).toStringAsFixed(2)}B';
    if (value >= 1e6) return '\$${(value / 1e6).toStringAsFixed(2)}M';
    if (value >= 1e3) return '\$${(value / 1e3).toStringAsFixed(2)}K';
    return '\$${value.toStringAsFixed(2)}';
  }

  static String formatCompactNumber(double? value, {String suffix = ''}) {
    if (value == null || value <= 0) return '--';
    final unit = suffix.isEmpty ? '' : ' $suffix';
    if (value >= 1e12) return '${(value / 1e12).toStringAsFixed(2)}T$unit';
    if (value >= 1e9) return '${(value / 1e9).toStringAsFixed(2)}B$unit';
    if (value >= 1e6) return '${(value / 1e6).toStringAsFixed(2)}M$unit';
    if (value >= 1e3) return '${(value / 1e3).toStringAsFixed(1)}K$unit';
    return '${value.toStringAsFixed(0)}$unit';
  }

  static String formatPercent(double value) {
    final sign = value >= 0 ? '+' : '';
    return '$sign${value.toStringAsFixed(2)}%';
  }

  static String formatChartAxisTime(DateTime dt, {required bool showDate}) {
    if (!showDate) {
      final hh = dt.hour.toString().padLeft(2, '0');
      final mm = dt.minute.toString().padLeft(2, '0');
      return '$hh:$mm';
    }
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[dt.month - 1]} ${dt.day}';
  }

  static String formatFullTimestamp(DateTime dt) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    return '${months[dt.month - 1]} ${dt.day}, ${dt.year} • $hh:$mm';
  }

  static String _withCommas(double value, int decimals) {
    final parts = value.toStringAsFixed(decimals).split('.');
    final intPart = parts[0];
    final buffer = StringBuffer();
    var count = 0;
    for (var i = intPart.length - 1; i >= 0; i--) {
      final ch = intPart[i];
      if (ch == '-') {
        buffer.write(ch);
        continue;
      }
      if (count > 0 && count % 3 == 0) {
        buffer.write(',');
      }
      buffer.write(ch);
      count++;
    }
    final formattedInt = buffer.toString().split('').reversed.join();
    return decimals > 0 ? '$formattedInt.${parts[1]}' : formattedInt;
  }
}
