// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get chooseAdvisor => 'Pick your advisor, the first one is on us.';

  @override
  String get buyOthersLater => 'You can get the others later';

  @override
  String get comingSoon => 'Coming soon';

  @override
  String get next => 'Next';

  @override
  String get privacyTitle => 'Just between us';

  @override
  String get privacyBody =>
      'What you write stays on this phone. Not even we can see it.';

  @override
  String get letsStart => 'Let\'s start';

  @override
  String get salaryTitle => 'How much do you take home a month?';

  @override
  String get salaryBody =>
      'I\'ll set your limits from this. You can change them anytime.';

  @override
  String get salaryLabel => 'Monthly income';

  @override
  String get skip => 'Skip for now';

  @override
  String get categoriesTitle => 'What do you spend money on?';

  @override
  String get categoriesBody =>
      'Turn off what you don\'t use, add what\'s missing.';

  @override
  String get newCategoryHint => 'For example, pets';

  @override
  String get add => 'Add';

  @override
  String get ready => 'I\'m ready';

  @override
  String get catRent => 'Rent';

  @override
  String get catBills => 'Bills';

  @override
  String get catFood => 'Food';

  @override
  String get catCosmetics => 'Cosmetics';

  @override
  String get catClothing => 'Clothing';

  @override
  String get catTech => 'Tech';

  @override
  String get catTransport => 'Transport';

  @override
  String get catFun => 'Fun';

  @override
  String get left => 'left';

  @override
  String get overIncome => 'You\'re over your income';

  @override
  String get spent => 'Spent';

  @override
  String spentAmount(String amount) {
    return 'Spent: $amount';
  }

  @override
  String get thisMonth => 'This month';

  @override
  String get compare => 'Compare';

  @override
  String get compareSoon => 'Comparison is coming soon';

  @override
  String get addExpense => 'Add expense';

  @override
  String get typeThenTap => 'Type the amount, tap a category';

  @override
  String saved(String amount, String category) {
    return '$amount saved to $category';
  }

  @override
  String get undo => 'Undo';

  @override
  String get reasonNeed => 'Need';

  @override
  String get reasonWork => 'Work';

  @override
  String get reasonTreat => 'Treated myself';

  @override
  String get monthlyLimit => 'Monthly limit';

  @override
  String get saveLimit => 'Save limit';

  @override
  String get thisMonthExpenses => 'This month\'s expenses';

  @override
  String get none => 'Nothing yet.';

  @override
  String get delete => 'Delete';

  @override
  String get close => 'Close';

  @override
  String get erase => 'Delete last digit';

  @override
  String advisorHint(String name) {
    return '$name. Drag and drop onto a card.';
  }
}
