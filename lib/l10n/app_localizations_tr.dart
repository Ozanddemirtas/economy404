// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get chooseAdvisor => 'Danışmanını seç, ilki bizden.';

  @override
  String get buyOthersLater => 'Diğerlerini sonra ayrıca alabilirsin';

  @override
  String get comingSoon => 'Yakında';

  @override
  String get next => 'Devam';

  @override
  String get privacyTitle => 'Aramızda kalır';

  @override
  String get privacyBody =>
      'Yazdıkların sadece bu telefonda. Biz bile göremeyiz.';

  @override
  String get letsStart => 'Hadi başlayalım';

  @override
  String get salaryTitle => 'Ayda eline ne kadar geçiyor?';

  @override
  String get salaryBody =>
      'Limitlerini buna göre hazırlayacağım. İstediğin zaman değiştirirsin.';

  @override
  String get salaryLabel => 'Aylık gelir';

  @override
  String get skip => 'Şimdilik geç';

  @override
  String get categoriesTitle => 'Nelere para harcıyorsun?';

  @override
  String get categoriesBody => 'Kullanmadıklarını kapat, eksik varsa ekle.';

  @override
  String get newCategoryHint => 'Örneğin evcil hayvan';

  @override
  String get add => 'Ekle';

  @override
  String get ready => 'Hazırım';

  @override
  String get catRent => 'Kira';

  @override
  String get catBills => 'Faturalar';

  @override
  String get catFood => 'Gıda';

  @override
  String get catCosmetics => 'Kozmetik';

  @override
  String get catClothing => 'Giyim';

  @override
  String get catTech => 'Teknoloji';

  @override
  String get catTransport => 'Ulaşım';

  @override
  String get catFun => 'Eğlence';

  @override
  String get left => 'kaldı';

  @override
  String get overIncome => 'Gelirini aştın';

  @override
  String get spent => 'Harcanan';

  @override
  String spentAmount(String amount) {
    return 'Harcanan: $amount';
  }

  @override
  String get thisMonth => 'Bu ay';

  @override
  String get compare => 'Karşılaştır';

  @override
  String get compareSoon => 'Karşılaştırma yakında';

  @override
  String get addExpense => 'Harcama ekle';

  @override
  String get typeThenTap => 'Tutarı yaz, kaleme dokun';

  @override
  String saved(String amount, String category) {
    return '$amount $category kaydedildi';
  }

  @override
  String get undo => 'Geri al';

  @override
  String get reasonNeed => 'İhtiyaç';

  @override
  String get reasonWork => 'İş';

  @override
  String get reasonTreat => 'Kendimi şımarttım';

  @override
  String get monthlyLimit => 'Aylık limit';

  @override
  String get saveLimit => 'Limiti kaydet';

  @override
  String get thisMonthExpenses => 'Bu ayki harcamalar';

  @override
  String get none => 'Henüz yok.';

  @override
  String get delete => 'Sil';

  @override
  String get close => 'Kapat';

  @override
  String get erase => 'Son rakamı sil';

  @override
  String advisorHint(String name) {
    return '$name. Sürükleyip bir kartın üstüne bırak.';
  }
}
