import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

/// Metindeki rakamların sayı değeri; ayraçlar yok sayılır.
int digitsOf(String text) => int.tryParse(text.replaceAll(RegExp(r'\D'), '')) ?? 0;

/// Yazarken binlik ayraç koyar, en fazla dokuz hane alır.
class GroupedDigits extends TextInputFormatter {
  GroupedDigits(this.locale);
  final String locale;

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    var digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    if (digits.length > 9) return oldValue;
    if (digits.isNotEmpty) {
      digits = NumberFormat.decimalPattern(locale).format(int.parse(digits));
    }
    return TextEditingValue(
      text: digits,
      selection: TextSelection.collapsed(offset: digits.length),
    );
  }
}
