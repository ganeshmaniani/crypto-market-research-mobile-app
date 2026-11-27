import 'package:intl/intl.dart';

class Formatters {
  const Formatters._();

  static final NumberFormat _standardCurrency = NumberFormat.currency(
    symbol: r'$',
    decimalDigits: 2,
  );

  static final NumberFormat _subDollarCurrency = NumberFormat.currency(
    symbol: r'$',
    decimalDigits: 4,
  );

  static final NumberFormat _microCurrency = NumberFormat.currency(
    symbol: r'$',
    decimalDigits: 6,
  );

  static final NumberFormat _compactCurrency = NumberFormat.compactCurrency(
    symbol: r'$',
    decimalDigits: 2,
  );

  static final NumberFormat _compactAxisCurrency = NumberFormat.compactCurrency(
    symbol: r'$',
    decimalDigits: 1,
  );

  static final NumberFormat _compactNumber = NumberFormat.compact();
  static final NumberFormat _integerNumber = NumberFormat.decimalPattern();

  static final DateFormat _intradayAxisDate = DateFormat('HH:mm');
  static final DateFormat _multiDayAxisDate = DateFormat('MMM d');
  static final DateFormat _tooltipDate = DateFormat('MMM d, HH:mm');
  static final DateFormat _fullDateTime = DateFormat('MMM d, yyyy · HH:mm');

  static String formatPrice(double? price) {
    if (price == null) return '--';
    final absPrice = price.abs();
    if (absPrice == 0 || absPrice >= 1) {
      return _standardCurrency.format(price);
    }
    if (absPrice >= 0.01) {
      return _subDollarCurrency.format(price);
    }
    return _microCurrency.format(price);
  }

  static String formatCompactPrice(double? price) {
    if (price == null) return '--';
    if (price.abs() >= 1000) {
      return _compactAxisCurrency.format(price);
    }
    return formatPrice(price);
  }

  static String formatCompactCurrency(double? value) {
    if (value == null) return '--';
    return _compactCurrency.format(value);
  }

  static String formatPercentage(double? value) {
    if (value == null) return '--';
    final prefix = value > 0 ? '+' : '';
    return '$prefix${value.toStringAsFixed(2)}%';
  }

  static String formatSharePercentage(double? value) {
    if (value == null) return '--';
    return '${value.toStringAsFixed(2)}%';
  }

  static String formatInteger(int? value) {
    if (value == null) return '--';
    return _integerNumber.format(value);
  }

  static String formatSupply(double? value, {String? symbol}) {
    if (value == null) return '--';
    final formatted = _compactNumber.format(value);
    if (symbol != null && symbol.trim().isNotEmpty) {
      return '$formatted ${symbol.trim()}';
    }
    return formatted;
  }

  static String formatChartAxisDate(
    DateTime dateTime, {
    required bool isIntraday,
  }) {
    return isIntraday
        ? _intradayAxisDate.format(dateTime)
        : _multiDayAxisDate.format(dateTime);
  }

  static String formatChartTooltipDate(DateTime dateTime) {
    return _tooltipDate.format(dateTime);
  }

  static String formatDateTime(DateTime? dateTime) {
    if (dateTime == null) return '--';
    return _fullDateTime.format(dateTime.toLocal());
  }
}
