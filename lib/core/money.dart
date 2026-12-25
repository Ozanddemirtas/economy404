import 'package:intl/intl.dart';

/// Para her yerde `int` kuruştur; burada `double`'a çevrilmeden yazılır.
String formatMoney(int kurus, String locale, String currency) {
  final abs = kurus.abs();
  final decimal = NumberFormat.decimalPattern(locale);
  var number = decimal.format(abs ~/ 100);
  final rest = abs % 100;
  if (rest != 0) {
    number += '${decimal.symbols.DECIMAL_SEP}${rest.toString().padLeft(2, '0')}';
  }
  final sign = kurus < 0 ? '-' : '';
  if (currency == 'TRY') return '$sign$number TL';
  final symbol = NumberFormat.simpleCurrency(locale: locale, name: currency).currencySymbol;
  return '$sign$symbol$number';
}

/// Cihaz bölgesinin para birimi.
String currencyFor(String locale) {
  try {
    return NumberFormat.simpleCurrency(locale: locale).currencyName ?? 'USD';
  } on ArgumentError {
    return 'USD';
  }
}

/// Tuş takımı metni: "12,5" → 1250.
int parseKeypad(String input) {
  final parts = input.split(',');
  final whole = int.tryParse(parts[0]) ?? 0;
  final fraction = parts.length > 1 ? parts[1].padRight(2, '0').substring(0, 2) : '00';
  return whole * 100 + int.parse(fraction);
}

/// Bir tuşa basınca yeni metin. `<` son karakteri siler.
String pressKey(String current, String key) {
  if (key == '<') return current.isEmpty ? '' : current.substring(0, current.length - 1);
  final comma = current.indexOf(',');
  if (key == ',') {
    if (comma >= 0) return current;
    return current.isEmpty ? '0,' : '$current,';
  }
  if (comma >= 0) return current.length - comma > 2 ? current : '$current$key';
  if (current == '0') return key;
  return current.length >= 9 ? current : '$current$key';
}
