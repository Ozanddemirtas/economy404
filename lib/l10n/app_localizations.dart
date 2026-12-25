import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_tr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('tr'),
  ];

  /// No description provided for @chooseAdvisor.
  ///
  /// In tr, this message translates to:
  /// **'Danışmanını seç, ilki bizden.'**
  String get chooseAdvisor;

  /// No description provided for @buyOthersLater.
  ///
  /// In tr, this message translates to:
  /// **'Diğerlerini sonra ayrıca alabilirsin'**
  String get buyOthersLater;

  /// No description provided for @comingSoon.
  ///
  /// In tr, this message translates to:
  /// **'Yakında'**
  String get comingSoon;

  /// No description provided for @next.
  ///
  /// In tr, this message translates to:
  /// **'Devam'**
  String get next;

  /// No description provided for @privacyTitle.
  ///
  /// In tr, this message translates to:
  /// **'Aramızda kalır'**
  String get privacyTitle;

  /// No description provided for @privacyBody.
  ///
  /// In tr, this message translates to:
  /// **'Yazdıkların sadece bu telefonda. Biz bile göremeyiz.'**
  String get privacyBody;

  /// No description provided for @letsStart.
  ///
  /// In tr, this message translates to:
  /// **'Hadi başlayalım'**
  String get letsStart;

  /// No description provided for @salaryTitle.
  ///
  /// In tr, this message translates to:
  /// **'Ayda eline ne kadar geçiyor?'**
  String get salaryTitle;

  /// No description provided for @salaryBody.
  ///
  /// In tr, this message translates to:
  /// **'Limitlerini buna göre hazırlayacağım. İstediğin zaman değiştirirsin.'**
  String get salaryBody;

  /// No description provided for @salaryLabel.
  ///
  /// In tr, this message translates to:
  /// **'Aylık gelir'**
  String get salaryLabel;

  /// No description provided for @skip.
  ///
  /// In tr, this message translates to:
  /// **'Şimdilik geç'**
  String get skip;

  /// No description provided for @categoriesTitle.
  ///
  /// In tr, this message translates to:
  /// **'Nelere para harcıyorsun?'**
  String get categoriesTitle;

  /// No description provided for @categoriesBody.
  ///
  /// In tr, this message translates to:
  /// **'Kullanmadıklarını kapat, eksik varsa ekle.'**
  String get categoriesBody;

  /// No description provided for @newCategoryHint.
  ///
  /// In tr, this message translates to:
  /// **'Örneğin evcil hayvan'**
  String get newCategoryHint;

  /// No description provided for @add.
  ///
  /// In tr, this message translates to:
  /// **'Ekle'**
  String get add;

  /// No description provided for @ready.
  ///
  /// In tr, this message translates to:
  /// **'Hazırım'**
  String get ready;

  /// No description provided for @catRent.
  ///
  /// In tr, this message translates to:
  /// **'Kira'**
  String get catRent;

  /// No description provided for @catBills.
  ///
  /// In tr, this message translates to:
  /// **'Faturalar'**
  String get catBills;

  /// No description provided for @catFood.
  ///
  /// In tr, this message translates to:
  /// **'Gıda'**
  String get catFood;

  /// No description provided for @catCosmetics.
  ///
  /// In tr, this message translates to:
  /// **'Kozmetik'**
  String get catCosmetics;

  /// No description provided for @catClothing.
  ///
  /// In tr, this message translates to:
  /// **'Giyim'**
  String get catClothing;

  /// No description provided for @catTech.
  ///
  /// In tr, this message translates to:
  /// **'Teknoloji'**
  String get catTech;

  /// No description provided for @catTransport.
  ///
  /// In tr, this message translates to:
  /// **'Ulaşım'**
  String get catTransport;

  /// No description provided for @catFun.
  ///
  /// In tr, this message translates to:
  /// **'Eğlence'**
  String get catFun;

  /// No description provided for @left.
  ///
  /// In tr, this message translates to:
  /// **'kaldı'**
  String get left;

  /// No description provided for @overIncome.
  ///
  /// In tr, this message translates to:
  /// **'Gelirini aştın'**
  String get overIncome;

  /// No description provided for @spent.
  ///
  /// In tr, this message translates to:
  /// **'Harcanan'**
  String get spent;

  /// No description provided for @spentAmount.
  ///
  /// In tr, this message translates to:
  /// **'Harcanan: {amount}'**
  String spentAmount(String amount);

  /// No description provided for @thisMonth.
  ///
  /// In tr, this message translates to:
  /// **'Bu ay'**
  String get thisMonth;

  /// No description provided for @compare.
  ///
  /// In tr, this message translates to:
  /// **'Karşılaştır'**
  String get compare;

  /// No description provided for @compareSoon.
  ///
  /// In tr, this message translates to:
  /// **'Karşılaştırma yakında'**
  String get compareSoon;

  /// No description provided for @addExpense.
  ///
  /// In tr, this message translates to:
  /// **'Harcama ekle'**
  String get addExpense;

  /// No description provided for @typeThenTap.
  ///
  /// In tr, this message translates to:
  /// **'Tutarı yaz, kaleme dokun'**
  String get typeThenTap;

  /// No description provided for @saved.
  ///
  /// In tr, this message translates to:
  /// **'{amount} {category} kaydedildi'**
  String saved(String amount, String category);

  /// No description provided for @undo.
  ///
  /// In tr, this message translates to:
  /// **'Geri al'**
  String get undo;

  /// No description provided for @reasonNeed.
  ///
  /// In tr, this message translates to:
  /// **'İhtiyaç'**
  String get reasonNeed;

  /// No description provided for @reasonWork.
  ///
  /// In tr, this message translates to:
  /// **'İş'**
  String get reasonWork;

  /// No description provided for @reasonTreat.
  ///
  /// In tr, this message translates to:
  /// **'Kendimi şımarttım'**
  String get reasonTreat;

  /// No description provided for @monthlyLimit.
  ///
  /// In tr, this message translates to:
  /// **'Aylık limit'**
  String get monthlyLimit;

  /// No description provided for @saveLimit.
  ///
  /// In tr, this message translates to:
  /// **'Limiti kaydet'**
  String get saveLimit;

  /// No description provided for @thisMonthExpenses.
  ///
  /// In tr, this message translates to:
  /// **'Bu ayki harcamalar'**
  String get thisMonthExpenses;

  /// No description provided for @none.
  ///
  /// In tr, this message translates to:
  /// **'Henüz yok.'**
  String get none;

  /// No description provided for @delete.
  ///
  /// In tr, this message translates to:
  /// **'Sil'**
  String get delete;

  /// No description provided for @close.
  ///
  /// In tr, this message translates to:
  /// **'Kapat'**
  String get close;

  /// No description provided for @erase.
  ///
  /// In tr, this message translates to:
  /// **'Son rakamı sil'**
  String get erase;

  /// No description provided for @advisorHint.
  ///
  /// In tr, this message translates to:
  /// **'{name}. Sürükleyip bir kartın üstüne bırak.'**
  String advisorHint(String name);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'tr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'tr':
      return AppLocalizationsTr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
