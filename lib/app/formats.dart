import 'dart:ui';

import 'package:intl/intl.dart';

import '../core/money.dart';

/// Cihaz bölgesinden sayı biçimi ve para birimi.
class Formats {
  Formats._(this.locale, this.currency);

  factory Formats.of(Locale device) {
    final locale =
        Intl.verifiedLocale(
          device.toString(),
          NumberFormat.localeExists,
          onFailure: (_) => 'en_US',
        )!;
    const byCountry = {
      'TR': 'TRY', 'US': 'USD', 'GB': 'GBP', 'DE': 'EUR', 'FR': 'EUR', //
      'NL': 'EUR', 'IT': 'EUR', 'ES': 'EUR', 'AT': 'EUR', 'BE': 'EUR',
    };
    return Formats._(locale, byCountry[device.countryCode] ?? currencyFor(locale));
  }

  final String locale;
  final String currency;

  String money(int kurus) => formatMoney(kurus, locale, currency);
}
